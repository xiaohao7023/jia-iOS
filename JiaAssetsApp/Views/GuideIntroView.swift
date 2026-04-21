import SwiftUI

struct GuideIntroView: View {
    let previewMode: Bool
    let onStartAssessment: () -> Void
    let onDismiss: () -> Void

    private let deepBlue = Color.jiaTextPrimary
    private let brightBlue = Color.jiaPrimary
    private let mutedGray = Color.jiaTextSecondary

    var body: some View {
        ZStack {
            Color.jiaBackground
                .ignoresSafeArea()

            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 0) {
                    // 模块A：主标题 + 副标题
                    moduleA
                        .padding(.top, geo.size.height * 0.08)

                    // 模块B：产品核心理念
                    moduleB
                        .padding(.top, 40)

                    // 模块C：核心价值描述
                    moduleC
                        .padding(.top, 30)

                    Spacer()

                    // 模块D：行动按钮
                    moduleD
                        .padding(.bottom, geo.safeAreaInsets.bottom + 24)
                }
                .padding(.horizontal, 28)
            }
        }
    }

    // MARK: - Module A
    private var moduleA: some View {
        VStack(alignment: .leading, spacing: 12) {
            appIconImage
                .padding(.bottom, 8)

            Text(L10n.Guide.welcomeTo.localized)
                .font(.system(size: 20, weight: .medium, design: .default))
                .foregroundColor(mutedGray)

            Text(L10n.Guide.appName.localized)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(deepBlue)
                .lineSpacing(1.2)

            Text(L10n.Guide.tagline.localized)
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(mutedGray)
                .padding(.top, 4)
        }
    }

    // MARK: - Module B
    private var moduleB: some View {
        VStack(alignment: .leading, spacing: 14) {
            bulletItem(L10n.Guide.bullet1.localized)
            bulletItem(L10n.Guide.bullet2.localized)
            bulletItem(L10n.Guide.bullet3.localized)
        }
        .lineSpacing(1.5)
    }

    private func bulletItem(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("▸")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(brightBlue)
                .padding(.top, 2)

            Text(text)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(deepBlue.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
    }

    // MARK: - Module C
    private var moduleC: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.Guide.valueTitle.localized)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(deepBlue)

            Text(L10n.Guide.valueDesc.localized)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(mutedGray)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(1.5)
        }
    }

    // MARK: - Module D
    private var moduleD: some View {
        VStack(spacing: 12) {
            Button(action: onStartAssessment) {
                Text(L10n.Guide.ctaButton.localized)
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(brightBlue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: brightBlue.opacity(0.25), radius: 8, x: 0, y: 4)
            }

            Button(action: onDismiss) {
                Text(previewMode ? L10n.Common.close.localized : L10n.Guide.skipButton.localized)
                    .font(.system(size: 16, weight: .medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.clear)
                    .foregroundColor(deepBlue)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(deepBlue, lineWidth: 1.5)
                    )
                    .cornerRadius(12)
            }
        }
    }

    // MARK: - App Icon
    private var appIconImage: some View {
        Group {
            if let uiImage = UIImage(named: "AppLogo") {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.jiaPrimary.opacity(0.15), radius: 16, x: 0, y: 6)
            } else {
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 40))
                    .foregroundColor(brightBlue)
                    .frame(width: 72, height: 72)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: Color.jiaPrimary.opacity(0.15), radius: 16, x: 0, y: 6)
                    )
            }
        }
    }
}
