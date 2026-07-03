import SwiftUI

// MARK: - Progress Ring

/// 环形进度条组件，用于显示整体完成进度
struct ProgressRing: View {
    let progress: Double          // 0.0 ~ 1.0
    let completed: Int
    let total: Int
    var size: CGFloat = 140
    var lineWidth: CGFloat = 12

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            // 背景圆环
            Circle()
                .stroke(
                    Color.green.opacity(0.15),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )

            // 进度圆环
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [.green, .mint, .green]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: animatedProgress)

            // 中间文字
            VStack(spacing: 4) {
                Text("\(completed)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text("/ \(total)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("已服用")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - Linear Progress Bar

/// 线性进度条，用于补剂行
struct LinearProgressBar: View {
    let progress: Double  // 0.0 ~ 1.0
    var height: CGFloat = 6
    var color: Color = .green

    @State private var animatedProgress: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(color.opacity(0.15))
                    .frame(height: height)

                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [color, color.opacity(0.7)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * animatedProgress, height: height)
                    .animation(.easeInOut(duration: 0.5), value: animatedProgress)
            }
        }
        .frame(height: height)
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        ProgressRing(progress: 0.625, completed: 5, total: 8)
        LinearProgressBar(progress: 0.625)
            .padding(.horizontal, 40)
    }
}
