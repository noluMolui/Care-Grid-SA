import { fireEvent, render, screen, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { beforeEach, describe, expect, it, vi } from 'vitest'

const mocks = vi.hoisted(() => ({
  listPeerCircles: vi.fn(),
  listCirclePosts: vi.fn(),
  listCircleReplies: vi.fn(),
  createCircleReply: vi.fn(),
  createCirclePost: vi.fn(),
  joinCircle: vi.fn(),
  leaveCircle: vi.fn(),
}))

const appContext = vi.hoisted(() => ({ authUser: { id: 'user-1' } }))

vi.mock('../../src/lib/repositories', () => mocks)
vi.mock('../../src/context/AppContext', () => ({
  useAppContext: () => appContext,
}))

import { S5PeerSupport } from '../../src/screens/S5PeerSupport'

describe('S5 peer support', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    mocks.listPeerCircles.mockResolvedValue([{
      id: 'circle-1',
      name: 'Night Shift Support',
      description: 'Peer support for night-shift teams.',
      joined: true,
    }])
    mocks.listCirclePosts.mockResolvedValue([{
      id: 'post-1',
      author_id: 'peer-1',
      body: 'How do you recover after a difficult shift?',
      category: 'Night Shift Support',
      circle_id: 'circle-1',
      is_anonymous: true,
      created_at: '2026-12-02T10:00:00.000Z',
      updated_at: '2026-12-02T10:00:00.000Z',
    }])
    mocks.listCircleReplies.mockResolvedValue([])
    mocks.createCircleReply.mockResolvedValue({
      id: 'reply-1',
      post_id: 'post-1',
      circle_id: 'circle-1',
      author_id: 'user-1',
      body: 'I take time to decompress.',
      is_anonymous: true,
      created_at: '2026-12-02T10:01:00.000Z',
    })
  })

  it('loads circles and persists replies to a circle discussion', async () => {
    render(<MemoryRouter><S5PeerSupport /></MemoryRouter>)

    expect(await screen.findByRole('heading', { name: 'Night Shift Support' })).toBeInTheDocument()
    expect(mocks.listPeerCircles).toHaveBeenCalledWith('user-1')

    fireEvent.click(screen.getByRole('button', { name: 'Open circle' }))
    expect(await screen.findByText('How do you recover after a difficult shift?')).toBeInTheDocument()

    fireEvent.change(screen.getByLabelText('Write a reply'), { target: { value: 'I take time to decompress.' } })
    fireEvent.click(screen.getByRole('button', { name: 'Post reply' }))

    await waitFor(() => expect(mocks.createCircleReply).toHaveBeenCalledWith({
      circle_id: 'circle-1',
      post_id: 'post-1',
      author_id: 'user-1',
      body: 'I take time to decompress.',
      is_anonymous: true,
    }))
    expect(await screen.findByText('I take time to decompress.')).toBeInTheDocument()
  })

  it('requires membership before loading circle discussions', async () => {
    mocks.listPeerCircles.mockResolvedValue([{
      id: 'circle-1',
      name: 'Night Shift Support',
      description: 'Peer support for night-shift teams.',
      joined: false,
    }])

    render(<MemoryRouter><S5PeerSupport /></MemoryRouter>)
    fireEvent.click(await screen.findByRole('button', { name: 'Open circle' }))
    expect(await screen.findByText('Join this circle to view its discussions and replies.')).toBeInTheDocument()
    expect(mocks.listCirclePosts).not.toHaveBeenCalled()

    fireEvent.click(screen.getByRole('button', { name: 'Join circle' }))
    await waitFor(() => expect(mocks.joinCircle).toHaveBeenCalledWith('circle-1', 'user-1'))
    expect(await screen.findByText('How do you recover after a difficult shift?')).toBeInTheDocument()
  })
})
