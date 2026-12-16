import SwiftUI

/// The two generated contracts use different enums for the same token scale.
extension SpaceTokens {
  func stackStep(_ step: Double?) -> CGFloat {
    switch step {
    case 0: s0
    case 0.5: s0_5
    case 1: s1
    case 1.5: s1_5
    case 2: s2
    case 3: s3
    case 4: s4
    case 5: s5
    case 6: s6
    case 8: s8
    case 10: s10
    default: 0
    }
  }
}

struct StackMetrics {
  let gap: CGFloat
  let padding: EdgeInsets
  let main: HStackHAlign
  let cross: HStackVAlign
  let wrap: HStackWrap
  let scroll: Bool

  init(space: SpaceTokens, gap: Double?, all: Double?, inline: Double?, start: Double?, end: Double?,
       block: Double?, top: Double?, bottom: Double?, main: String?, cross: String?, wrap: String?, scroll: Bool?) {
    self.gap = space.stackStep(gap)
    padding = EdgeInsets(top: space.stackStep(top ?? block ?? all),
                         leading: space.stackStep(start ?? inline ?? all),
                         bottom: space.stackStep(bottom ?? block ?? all),
                         trailing: space.stackStep(end ?? inline ?? all))
    self.main = HStackHAlign(rawValue: main ?? "") ?? .start
    self.cross = HStackVAlign(rawValue: cross ?? "") ?? .stretch
    self.wrap = HStackWrap(rawValue: wrap ?? "") ?? .nowrap
    self.scroll = scroll == true
  }

  func distribution(free: CGFloat, count: Int) -> (offset: CGFloat, extra: CGFloat) {
    guard count > 0, free > 0 else { return (0, 0) }
    let n = CGFloat(count)
    switch main {
    case .start: return (0, 0)
    case .center: return (free / 2, 0)
    case .end: return (free, 0)
    case .between: return (0, count > 1 ? free / (n - 1) : 0)
    case .around: return (free / (2 * n), free / n)
    case .evenly: return (free / (n + 1), free / (n + 1))
    }
  }
}

/// Positions are logical. SwiftUI mirrors them once in RTL, including wrapped columns.
struct AstryxStackLayout: Layout {
  let horizontal: Bool
  let metrics: StackMetrics

  private struct Cell {
    let index: Int
    var length: CGFloat
    var breadth: CGFloat
  }

  private struct Line {
    var cells: [Cell] = []
    var length: CGFloat = 0
    var breadth: CGFloat = 0
  }

  private func size(_ main: CGFloat, _ cross: CGFloat) -> CGSize {
    horizontal ? CGSize(width: main, height: cross) : CGSize(width: cross, height: main)
  }

  private func proposal(_ main: CGFloat?, _ cross: CGFloat?) -> ProposedViewSize {
    ProposedViewSize(width: horizontal ? main : cross, height: horizontal ? cross : main)
  }

  private func measure(_ subviews: Subviews, _ i: Int, _ main: CGFloat?, _ cross: CGFloat?) -> Cell {
    let s = subviews[i].sizeThatFits(proposal(main, cross))
    return Cell(index: i, length: horizontal ? s.width : s.height, breadth: horizontal ? s.height : s.width)
  }

  private func lines(_ subviews: Subviews, limit: CGFloat?, cross: CGFloat?) -> [Line] {
    var result: [Line] = []
    var line = Line()
    let wraps = metrics.wrap != .nowrap
    let crossLimit = wraps || horizontal ? nil : cross
    for i in subviews.indices {
      var cell = measure(subviews, i, nil, crossLimit)
      if let limit, cell.length > limit {
        cell = measure(subviews, i, limit, crossLimit)
      }
      if wraps, let limit, !line.cells.isEmpty, line.length + metrics.gap + cell.length > limit {
        result.append(line)
        line = Line()
      }
      line.length += (line.cells.isEmpty ? 0 : metrics.gap) + cell.length
      line.breadth = max(line.breadth, cell.breadth)
      line.cells.append(cell)
    }
    if !line.cells.isEmpty { result.append(line) }

    // Preserve fixed-width children. Share remaining room between flexible
    // ones and remeasure their wrapped text before computing the row height.
    if !wraps, let limit, line.length > limit, !line.cells.isEmpty {
      let sorted = line.cells.sorted { $0.length < $1.length }
      let gaps = metrics.gap * CGFloat(sorted.count - 1)
      var room = max(0, limit - gaps)
      var pending = sorted
      while !pending.isEmpty {
        let share = room / CGFloat(pending.count)
        let previous = pending.count
        pending.removeAll { item in
          let proposed = measure(subviews, item.index, min(item.length, share), crossLimit)
          guard item.length <= share || proposed.length > share else { return false }
          line.cells[item.index] = proposed
          room = max(0, room - proposed.length)
          return true
        }
        if previous == pending.count {
          for item in pending { line.cells[item.index] = measure(subviews, item.index, share, crossLimit) }
          break
        }
      }
      line.length = line.cells.reduce(gaps) { $0 + $1.length }
      line.breadth = line.cells.map(\.breadth).max() ?? 0
      result[0] = line
    }
    return result
  }

  private func extent(_ lines: [Line]) -> CGFloat {
    lines.reduce(metrics.gap * CGFloat(max(0, lines.count - 1))) { $0 + $1.breadth }
  }

  func sizeThatFits(proposal p: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    guard !subviews.isEmpty else { return .zero }
    let w = p.width.flatMap { $0.isFinite ? $0 : nil }
    let h = p.height.flatMap { $0.isFinite ? $0 : nil }
    let main = horizontal ? w : h
    let cross = horizontal ? h : w
    let rows = lines(subviews, limit: main, cross: cross)
    let natural = rows.map(\.length).max() ?? 0
    return size(max(natural, main ?? 0), max(extent(rows), cross ?? 0))
  }

  func placeSubviews(in bounds: CGRect, proposal p: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let length = horizontal ? bounds.width : bounds.height
    let breadth = horizontal ? bounds.height : bounds.width
    let rows = lines(subviews, limit: length, cross: breadth)
    guard !rows.isEmpty else { return }
    let reverse = metrics.wrap == .wrapReverse
    let surplus = max(0, breadth - extent(rows)) / CGFloat(rows.count)
    var lineOrigin: CGFloat = 0
    for row in rows {
      let span = row.breadth + surplus
      let space = metrics.distribution(free: length - row.length, count: row.cells.count)
      var cursor = space.offset
      for cell in row.cells {
        let target = metrics.cross == .stretch ? span : cell.breadth
        let suggested = proposal(cell.length, target)
        let actual = subviews[cell.index].sizeThatFits(suggested)
        let height = horizontal ? actual.height : actual.width
        let offset: CGFloat = switch metrics.cross {
        case .start, .stretch: 0
        case .center: (span - height) / 2
        case .end: span - height
        }
        let pos = reverse ? breadth - lineOrigin - offset - height : lineOrigin + offset
        let origin = size(cursor, pos)
        subviews[cell.index].place(at: CGPoint(x: bounds.minX + origin.width, y: bounds.minY + origin.height),
                                   anchor: .topLeading, proposal: suggested)
        cursor += cell.length + metrics.gap + space.extra
      }
      lineOrigin += span + metrics.gap
    }
  }
}

struct StackContainer<Content: View>: View {
  let horizontal: Bool
  let metrics: StackMetrics
  let content: Content

  private var layout: some View {
    AstryxStackLayout(horizontal: horizontal, metrics: metrics) { content }
      .padding(metrics.padding)
  }

  var body: some View {
    if metrics.scroll {
      // A wrapped stack needs a bounded primary axis to decide where to break.
      let across = horizontal == (metrics.wrap == .nowrap)
      ScrollView(across ? .horizontal : .vertical) { layout }
        .scrollBounceBehavior(.basedOnSize)
    } else {
      layout
    }
  }
}
