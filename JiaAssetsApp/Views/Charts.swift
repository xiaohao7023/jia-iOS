import SwiftUI

struct LineChartView: View {
    let values: [Double]
    var color: Color = Color(hex: "#3A7BFF")
    var isMockData: Bool = false
    var onPointSelected: ((Int, Double) -> Void)? = nil

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let paddingX: CGFloat = 16
            let paddingY: CGFloat = 18
            let usableWidth = max(width - paddingX * 2, 1)
            let usableHeight = max(height - paddingY * 2, 1)
            let safeValues = values.isEmpty ? [0, 0] : values
            let maxValue = max(safeValues.max() ?? 0, 0)
            let minValue = min(safeValues.min() ?? 0, 0)
            let range = max(maxValue - minValue, 1)
            let divisor = max(safeValues.count - 1, 1)

            let yPosition: (Double) -> CGFloat = { value in
                height - paddingY - CGFloat((value - minValue) / range) * usableHeight
            }
            let axisY = (minValue < 0 && maxValue > 0) ? yPosition(0) : height - paddingY

            ZStack {
                // Zero axis line
                Path { path in
                    path.move(to: CGPoint(x: paddingX, y: axisY))
                    path.addLine(to: CGPoint(x: width - paddingX, y: axisY))
                }
                .stroke(Color(hex: "#E6EEFF"), lineWidth: 1)

                // Trend line
                Path { path in
                    for index in safeValues.indices {
                        let x = paddingX + usableWidth * CGFloat(index) / CGFloat(divisor)
                        let y = yPosition(safeValues[index])
                        if index == 0 {
                            path.move(to: CGPoint(x: x, y: y))
                        } else {
                            path.addLine(to: CGPoint(x: x, y: y))
                        }
                    }
                }
                .stroke(isMockData ? color.opacity(0.4) : color,
                        style: StrokeStyle(lineWidth: 2,
                                           lineCap: .round,
                                           lineJoin: .round,
                                           dash: isMockData ? [4, 4] : []))

                // Interactive points
                ForEach(Array(safeValues.enumerated()), id: \.offset) { index, value in
                    let x = paddingX + usableWidth * CGFloat(index) / CGFloat(divisor)
                    let y = yPosition(value)
                    Circle()
                        .fill(isMockData ? color.opacity(0.3) : color)
                        .frame(width: isMockData ? 4 : 6, height: isMockData ? 4 : 6)
                        .position(x: x, y: y)
                        .onTapGesture {
                            if !isMockData {
                                onPointSelected?(index, value)
                            }
                        }
                }

                if isMockData {
                    Text(L10n.Chart.simulatedData.localized)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(Color.jiaTextSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(4)
                        .position(x: width - paddingX - 2, y: paddingY - 2)
                }
            }
        }
    }
}

struct DonutChartView: View {
    let parts: [(Color, Double)]

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "#EEF2FF"), lineWidth: 12)
            ForEach(Array(parts.enumerated()), id: \.offset) { index, item in
                Circle()
                    .trim(from: start(index), to: end(index))
                    .stroke(item.0, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
        }
    }

    private func start(_ index: Int) -> Double {
        let sum = parts.prefix(index).map { $0.1 }.reduce(0, +)
        let total = max(parts.map { $0.1 }.reduce(0, +), 1)
        return sum / total
    }

    private func end(_ index: Int) -> Double {
        let sum = parts.prefix(index + 1).map { $0.1 }.reduce(0, +)
        let total = max(parts.map { $0.1 }.reduce(0, +), 1)
        return sum / total
    }
}
