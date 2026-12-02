import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import {
  createCircleReply,
  createPost,
  joinCircle,
  leaveCircle,
  listCirclePosts,
  listCircleReplies,
  listPeerCircles,
} from '../lib/repositories'
import type { CircleReply, PeerCircle, Post } from '../lib/supabase'
import { useAppContext } from '../context/AppContext'

export function S5PeerSupport() {
  const { authUser } = useAppContext()
  const [circles, setCircles] = useState<PeerCircle[]>([])
  const [selectedId, setSelectedId] = useState<string | null>(null)
  const [posts, setPosts] = useState<Post[]>([])
  const [repliesByPost, setRepliesByPost] = useState<Record<string, CircleReply[]>>({})
  const [search, setSearch] = useState('')
  const [postBody, setPostBody] = useState('')
  const [replyBodies, setReplyBodies] = useState<Record<string, string>>({})
  const [loading, setLoading] = useState(true)
  const [contentLoading, setContentLoading] = useState(false)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const contentRequest = useRef(0)

  const loadCircles = useCallback(async () => {
    if (!authUser) {
      setLoading(false)
      setError('Sign in to view peer support circles.')
      return
    }
    setLoading(true)
    setError(null)
    try {
      setCircles(await listPeerCircles(authUser.id))
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Unable to load peer circles.')
    } finally {
      setLoading(false)
    }
  }, [authUser])

  useEffect(() => {
    const timer = window.setTimeout(() => { void loadCircles() }, 0)
    return () => window.clearTimeout(timer)
  }, [loadCircles])

  const activeCircle = circles.find(circle => circle.id === selectedId) ?? null
  const filteredCircles = useMemo(() => {
    const term = search.trim().toLocaleLowerCase()
    if (!term) return circles
    return circles.filter(circle => `${circle.name} ${circle.description}`.toLocaleLowerCase().includes(term))
  }, [circles, search])

  const loadCircleContent = useCallback(async (circleId: string) => {
    const requestId = ++contentRequest.current
    setContentLoading(true)
    setError(null)
    setPosts([])
    setRepliesByPost({})
    try {
      const [circlePosts, circleReplies] = await Promise.all([
        listCirclePosts(circleId),
        listCircleReplies(circleId),
      ])
      if (requestId !== contentRequest.current) return
      setPosts(circlePosts)
      setRepliesByPost(circleReplies.reduce<Record<string, CircleReply[]>>((grouped, reply) => {
        grouped[reply.post_id] = [...(grouped[reply.post_id] ?? []), reply]
        return grouped
      }, {}))
    } catch (reason) {
      if (requestId !== contentRequest.current) return
      setError(reason instanceof Error ? reason.message : 'Unable to load circle discussions.')
    } finally {
      if (requestId === contentRequest.current) setContentLoading(false)
    }
  }, [])

  const openCircle = async (circle: PeerCircle) => {
    setSelectedId(circle.id)
    if (!circle.joined) {
      contentRequest.current += 1
      setContentLoading(false)
      setPosts([])
      setRepliesByPost({})
      setError(null)
      return
    }
    await loadCircleContent(circle.id)
  }

  const toggleMembership = async (circle: PeerCircle) => {
    if (!authUser) return
    setSaving(true)
    setError(null)
    try {
      const joining = !circle.joined
      if (!joining) {
        await leaveCircle(circle.id, authUser.id)
        contentRequest.current += 1
        setContentLoading(false)
        setPosts([])
        setRepliesByPost({})
      } else {
        await joinCircle(circle.id, authUser.id)
      }
      setCircles(current => current.map(item => item.id === circle.id ? { ...item, joined: !item.joined } : item))
      if (joining && selectedId === circle.id) await loadCircleContent(circle.id)
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Unable to update circle membership.')
    } finally {
      setSaving(false)
    }
  }

  const publishPost = async () => {
    if (!authUser || !activeCircle || !activeCircle.joined || !postBody.trim()) return
    setSaving(true)
    setError(null)
    try {
      const post = await createPost({
        author_id: authUser.id,
        body: postBody.trim(),
        category: 'General',
        circle_id: activeCircle.id,
        is_anonymous: true,
      })
      setPosts(current => [post, ...current])
      setPostBody('')
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Unable to publish to this circle.')
    } finally {
      setSaving(false)
    }
  }

  const publishReply = async (post: Post) => {
    if (!authUser || !activeCircle?.joined) return
    const body = (replyBodies[post.id] ?? '').trim()
    if (!body) return
    setSaving(true)
    setError(null)
    try {
      const reply = await createCircleReply({
        circle_id: activeCircle.id,
        post_id: post.id,
        author_id: authUser.id,
        body,
        is_anonymous: true,
      })
      setRepliesByPost(current => ({
        ...current,
        [post.id]: [...(current[post.id] ?? []), reply],
      }))
      setReplyBodies(current => ({ ...current, [post.id]: '' }))
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : 'Unable to post your reply.')
    } finally {
      setSaving(false)
    }
  }

  return <main className="screen circles-screen">
    <div className="review-strip" aria-live="polite">
      <span>⌁ Peer support circles</span>
      <strong>{loading || contentLoading ? 'Loading' : error ? 'Error' : 'Connected'}</strong>
      <span>Member-only posting</span>
    </div>
    {activeCircle ? <>
      <button className="text-button" onClick={() => {
        contentRequest.current += 1
        setContentLoading(false)
        setSelectedId(null)
      }}>← All circles</button>
      <h1>{activeCircle.name}</h1>
      <p>{activeCircle.description}</p>
      <section className="card stack">
        <div className="circle-card__title">
          <div>
            <h2>{activeCircle.joined ? 'You are a member' : 'Join this peer circle'}</h2>
            <small>Posts and replies are saved to CareGrid SA.</small>
          </div>
          <button className="button button--secondary" disabled={saving} onClick={() => void toggleMembership(activeCircle)}>
            {saving ? 'Saving…' : activeCircle.joined ? 'Leave circle' : 'Join circle'}
          </button>
        </div>
      </section>
      {activeCircle.joined && <section className="card stack">
        <h2>Start a discussion</h2>
        <label className="field">Write a circle post
          <textarea className="field__control" maxLength={2000} value={postBody} onChange={event => setPostBody(event.target.value)} />
        </label>
        <button className="button button--primary" disabled={saving || !postBody.trim()} onClick={() => void publishPost()}>
          {saving ? 'Publishing…' : 'Publish to circle'}
        </button>
      </section>}
      {error && <div className="error-card" role="alert">{error}<button className="button button--secondary" onClick={() => void openCircle(activeCircle)}>Retry</button></div>}
      {!activeCircle.joined && <div className="empty-card">Join this circle to view its discussions and replies.</div>}
      {activeCircle.joined && contentLoading && <div className="card" role="status">Loading circle discussions…</div>}
      {activeCircle.joined && !contentLoading && !error && posts.length === 0 && <div className="empty-card">No discussions yet. Members can start the first one.</div>}
      {activeCircle.joined && !contentLoading && <section className="stack">{posts.map(post => <article className="card stack" key={post.id}>
        <div className="post-meta"><strong>{post.is_anonymous ? 'Anonymous peer' : 'Peer clinician'}</strong><span>{new Date(post.created_at).toLocaleString()}</span></div>
        <p>{post.body}</p>
        <section className="stack" aria-label="Replies">
          {(repliesByPost[post.id] ?? []).map(reply => <div className="circle-discussion" key={reply.id}>
            <strong>{reply.is_anonymous ? 'Anonymous peer' : 'Peer clinician'}</strong>
            <p>{reply.body}</p>
          </div>)}
          {(repliesByPost[post.id] ?? []).length === 0 && <small>No replies yet.</small>}
        </section>
        {activeCircle.joined && <div className="stack">
          <label className="field">Write a reply
            <textarea className="field__control" maxLength={1000} value={replyBodies[post.id] ?? ''} onChange={event => setReplyBodies(current => ({ ...current, [post.id]: event.target.value }))} />
          </label>
          <button className="button button--secondary" disabled={saving || !(replyBodies[post.id] ?? '').trim()} onClick={() => void publishReply(post)}>
            {saving ? 'Sending…' : 'Post reply'}
          </button>
        </div>}
      </article>)}</section>}
    </> : <>
      <h1>Peer Debrief Circles</h1>
      <p>Join a confidential, anonymous space with fellow healthcare workers.</p>
      <div className="privacy-banner">♢ &nbsp; <strong>STRICT ANONYMITY PROTECTED</strong><small>Use peer circles without posting identifying details.</small></div>
      <div className="crisis-card"><strong>Need immediate trauma debriefing?</strong><a href="tel:0800212223">Call 0800 212 223 (Toll-Free / Zero-Rated)</a></div>
      <label className="field">Search peer circles
        <input className="field__control" value={search} onChange={event => setSearch(event.target.value)} placeholder="Search by circle or topic" />
      </label>
      {error && <div className="error-card" role="alert">{error}<button className="button button--secondary" onClick={() => void loadCircles()}>Retry</button></div>}
      {loading && <div className="card" role="status">Loading peer circles…</div>}
      {!loading && !error && filteredCircles.length === 0 && <div className="empty-card">No peer circles match your search.</div>}
      {!loading && <div className="stack">{filteredCircles.map(circle => <article className="circle-card card" key={circle.id}>
        <div className="circle-card__title"><span className="circle-icon">✚</span><div><h2>{circle.name}</h2><small>{circle.joined ? 'Member' : 'Open to join'}</small></div><span className="circle-tag">Peer support</span></div>
        <p>{circle.description}</p>
        <button className="button button--secondary" onClick={() => void openCircle(circle)}>Open circle</button>
      </article>)}</div>}
    </>}
  </main>
}
