(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-CONTENT (err u400))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-STREAM-ACTIVE (err u409))

(define-data-var content-counter uint u0)
(define-data-var stream-counter uint u0)

(define-map content-registry
  { content-id: uint }
  { title: (string-ascii 128), creator: principal, views: uint, duration-seconds: uint }
)

(define-map live-streams
  { stream-id: uint }
  { title: (string-ascii 128), broadcaster: principal, active: bool, viewer-count: uint }
)

(define-map view-history
  { viewer: principal, content-id: uint }
  { watch-time: uint, completion-percentage: uint }
)

(define-map creator-stats
  { creator: principal }
  { total-views: uint, content-count: uint, total-watch-time: uint }
)

(define-public (upload-content (title (string-ascii 128)) (duration-seconds uint))
  (begin
    (asserts! (> duration-seconds u0) ERR-INVALID-CONTENT)
    (let ((content-id (var-get content-counter)))
      (map-set content-registry
        { content-id: content-id }
        { title: title, creator: tx-sender, views: u0, duration-seconds: duration-seconds }
      )
      (let ((stats (map-get? creator-stats { creator: tx-sender })))
        (match stats
          s (map-set creator-stats
            { creator: tx-sender }
            { total-views: (get total-views s), content-count: (+ (get content-count s) u1), total-watch-time: (get total-watch-time s) }
          )
          (map-set creator-stats
            { creator: tx-sender }
            { total-views: u0, content-count: u1, total-watch-time: u0 }
          )
        )
      )
      (var-set content-counter (+ content-id u1))
      (ok content-id)
    )
  )
)

(define-public (record-view (content-id uint) (watch-time uint) (completion-percentage uint))
  (begin
    (asserts! (is-some (map-get? content-registry { content-id: content-id })) ERR-NOT-FOUND)
    (let ((content (unwrap! (map-get? content-registry { content-id: content-id }) ERR-NOT-FOUND)))
      (begin
        (map-set content-registry
          { content-id: content-id }
          { title: (get title content), creator: (get creator content), views: (+ (get views content) u1), duration-seconds: (get duration-seconds content) }
        )
        (map-set view-history
          { viewer: tx-sender, content-id: content-id }
          { watch-time: watch-time, completion-percentage: completion-percentage }
        )
        (let ((creator-stats-data (map-get? creator-stats { creator: (get creator content) })))
          (match creator-stats-data
            stats (map-set creator-stats
              { creator: (get creator content) }
              { total-views: (+ (get total-views stats) u1), content-count: (get content-count stats), total-watch-time: (+ (get total-watch-time stats) watch-time) }
            )
            (map-set creator-stats
              { creator: (get creator content) }
              { total-views: u1, content-count: u0, total-watch-time: watch-time }
            )
          )
        )
        (ok true)
      )
    )
  )
)

(define-public (start-live-stream (title (string-ascii 128)))
  (begin
    (let ((stream-id (var-get stream-counter)))
      (map-set live-streams
        { stream-id: stream-id }
        { title: title, broadcaster: tx-sender, active: true, viewer-count: u0 }
      )
      (var-set stream-counter (+ stream-id u1))
      (ok stream-id)
    )
  )
)

(define-public (end-live-stream (stream-id uint))
  (begin
    (let ((stream (unwrap! (map-get? live-streams { stream-id: stream-id }) ERR-NOT-FOUND)))
      (begin
        (asserts! (is-eq (get broadcaster stream) tx-sender) ERR-UNAUTHORIZED)
        (map-set live-streams
          { stream-id: stream-id }
          { title: (get title stream), broadcaster: (get broadcaster stream), active: false, viewer-count: (get viewer-count stream) }
        )
        (ok true)
      )
    )
  )
)

(define-read-only (get-content (content-id uint))
  (map-get? content-registry { content-id: content-id })
)

(define-read-only (get-live-stream (stream-id uint))
  (map-get? live-streams { stream-id: stream-id })
)

(define-read-only (get-creator-stats (creator principal))
  (map-get? creator-stats { creator: creator })
)

(define-read-only (get-view-history (viewer principal) (content-id uint))
  (map-get? view-history { viewer: viewer, content-id: content-id })
)

