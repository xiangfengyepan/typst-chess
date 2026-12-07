// The game loop: human tokens in, full game state out.
#import "engine.typ": apply, think, status

#let _over(s) = s not in ("ongoing", "check")

/// "white" / "black", or "random" decided by `seed`.
#let pick-side(side, seed) = {
  if side == "random" { if calc.rem(calc.abs(seed), 2) == 0 { "white" } else { "black" } } else { side }
}

/// Replays the game. `tokens`: the human's moves; `human`: "white" | "black".
/// Returns (start, human, plies, fen, turn, status, score, error) where each ply is
/// (san, uci, fen, by: "human" | "engine", score) and error is none or
/// (kind: "illegal" | "over", token, index, last, legal).
#let run(tokens, human, fen, depth, skill) = {
  let me = if human == "white" { "w" } else { "b" }
  let other = if me == "w" { "b" } else { "w" }
  let st = status(fen, ())
  let state = (fen: st.fen, turn: st.turn, status: st.status)
  let moves = ()
  let plies = ()
  let score = none
  let error = none

  for (i, tok) in tokens.enumerate() {
    let last = i == tokens.len() - 1
    if _over(state.status) {
      error = (kind: "over", token: tok, index: i, last: last, legal: ())
      break
    }
    if state.turn != me {
      let r = think(fen, moves, depth, skill)
      moves.push(r.uci)
      plies.push((san: r.san, uci: r.uci, fen: r.fen, by: "engine", score: r.score))
      score = r.score
      state = (fen: r.fen, turn: me, status: r.status)
      if _over(state.status) {
        error = (kind: "over", token: tok, index: i, last: last, legal: ())
        break
      }
    }
    let r = apply(fen, moves, tok)
    if not r.ok {
      error = (kind: "illegal", token: tok, index: i, last: last, legal: r.at("legal", default: ()))
      break
    }
    moves.push(r.uci)
    plies.push((san: r.san, uci: r.uci, fen: r.fen, by: "human", score: none))
    state = (fen: r.fen, turn: other, status: r.status)
  }

  if error == none and not _over(state.status) and state.turn != me {
    let r = think(fen, moves, depth, skill)
    plies.push((san: r.san, uci: r.uci, fen: r.fen, by: "engine", score: r.score))
    score = r.score
    state = (fen: r.fen, turn: me, status: r.status)
  }

  (
    start: fen,
    human: human,
    plies: plies,
    fen: state.fen,
    turn: state.turn,
    status: state.status,
    score: score,
    error: error,
  )
}
