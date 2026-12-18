import SwiftUI

@main
struct CardsMemoryApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Model

struct Card: Identifiable {
    let id: String
    let front: String
    let back: String
    let note: String
}

func parse(_ text: String) -> [Card] {
    // Одинаковые строки разрешены. Первое вхождение сохраняет прежний ID,
    // чтобы не потерять уже выбранные карточки после обновления приложения.
    var occurrences: [String: Int] = [:]

    return text.components(separatedBy: .newlines).compactMap { raw in
        let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty else { return nil }

        let parts = line.split(separator: "/", maxSplits: 2, omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        guard parts.count >= 2,
              !parts[0].isEmpty,
              !parts[1].isEmpty else { return nil }

        let occurrence = (occurrences[line] ?? 0) + 1
        occurrences[line] = occurrence
        let cardID = occurrence == 1 ? line : "\(line)\u{1F}duplicate-\(occurrence)"

        return Card(
            id: cardID,
            front: parts[0],
            back: parts[1],
            note: parts.count > 2 ? parts[2] : ""
        )
    }
}

func ids(_ text: String) -> Set<String> {
    Set(
        text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    )
}

// MARK: - Design

private enum CM {
    static let background = Color(hex: 0x09070D)
    static let surface = Color(hex: 0x17111F)
    static let surfaceRaised = Color(hex: 0x21182D)
    static let purple = Color(hex: 0xA978F0)
    static let lavender = Color(hex: 0xD4BDF7)
    static let white = Color(hex: 0xF5F0FA)
    static let muted = Color(hex: 0xA99DB5)
    static let border = Color(hex: 0x3A2C4A)
}

private extension Color {
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(CM.background)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                LinearGradient(
                    colors: [CM.lavender, CM.purple],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(CM.white)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(CM.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(CM.border, lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - Home

struct HomeView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("selected") private var selected = ""
    @State private var studying = false
    @State private var showingEmptyAlert = false
    @State private var appeared = false

    private var chosen: [Card] {
        let selectedIDs = ids(selected)
        return parse(base).filter { selectedIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 14) {
                    Image("AppIconMark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 54, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                    Text("CardsMemory")
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .foregroundStyle(CM.white)
                    Spacer()
                }
                .padding(.top, 14)

                Spacer(minLength: 30)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Запоминай легко.")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(CM.white)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)

                    Text("Несколько карточек каждый день — и слова останутся в памяти.")
                        .font(.system(size: 16))
                        .foregroundStyle(CM.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.bottom, 30)

                HStack(spacing: 10) {
                    Image(systemName: "rectangle.stack")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(CM.lavender)
                    Text("Выбрано карточек")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(CM.muted)
                    Spacer()
                    Text("\(chosen.count)")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(CM.white)
                }
                .padding(.horizontal, 4)
                .padding(.bottom, 13)

                Button {
                    if chosen.isEmpty {
                        showingEmptyAlert = true
                    } else {
                        studying = true
                    }
                } label: {
                    HStack(spacing: 12) {
                        Text("Начать обучение")
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                }
                .buttonStyle(PrimaryButtonStyle())

                NavigationLink {
                    BaseView()
                } label: {
                    HStack(spacing: 11) {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 19, weight: .medium))
                        Text("Моя база карточек")
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(CM.muted)
                    }
                    .padding(.horizontal, 5)
                    .frame(height: 66)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(CM.white)
                .padding(.top, 10)

                Spacer(minLength: 12)
            }
            .padding(.horizontal, 25)
            .background(CM.background.ignoresSafeArea())
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 12)
            .animation(.easeOut(duration: 0.65), value: appeared)
            .onAppear { appeared = true }
            .toolbar(.hidden, for: .navigationBar)
            .alert("Нет выбранных слов", isPresented: $showingEmptyAlert) {
                Button("Понятно", role: .cancel) {}
            } message: {
                Text("Откройте базу карточек и отметьте слова для изучения.")
            }
            .fullScreenCover(isPresented: $studying) {
                StudyView(queue: chosen.shuffled())
            }
        }
        .tint(CM.lavender)
    }
}

// MARK: - Library

struct BaseView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("selected") private var selected = ""
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var draft = ""
    @State private var appeared = false

    private var cards: [Card] { parse(base) }
    private var selectedIDs: Set<String> { ids(selected) }
    private var allSelected: Bool {
        !cards.isEmpty && cards.allSatisfy { selectedIDs.contains($0.id) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Твоя библиотека")
                        .font(.system(size: 29, weight: .bold, design: .rounded))
                        .foregroundStyle(CM.white)
                    Text("Управляй словами и выбирай, что повторить")
                        .font(.system(size: 14))
                        .foregroundStyle(CM.muted)
                }
                Spacer(minLength: 4)
            }
            .padding(.top, 12)
            .padding(.bottom, 22)

            HStack(spacing: 12) {
                statTile(value: "\(cards.count)", title: "Всего")
                statTile(value: "\(selectedIDs.intersection(Set(cards.map(\.id))).count)", title: "Выбрано")
            }
            .padding(.bottom, 16)

            Button {
                draft = base
                editing = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "square.and.pencil")
                    Text("Редактировать базу")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(CM.white)
                .padding(.horizontal, 18)
                .frame(height: 62)
                .background(CM.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(CM.border, lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .padding(.bottom, 22)

            HStack {
                Text("КАРТОЧКИ")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(2.4)
                    .foregroundStyle(CM.muted)
                Spacer()
                Button(allSelected ? "Снять все" : "Выбрать все") {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selected = allSelected ? "" : cards.map(\.id).joined(separator: "\n")
                    }
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(CM.lavender)
            }
            .padding(.bottom, 12)

            if cards.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "rectangle.stack")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(CM.lavender)
                    Text("Пока здесь пусто")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(CM.white)
                    Text("Добавь слова в базу, чтобы начать обучение.")
                        .font(.system(size: 14))
                        .foregroundStyle(CM.muted)
                        .multilineTextAlignment(.center)
                    Button("Добавить карточки") {
                        draft = base
                        editing = true
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 9) {
                        ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                            let isSelected = selectedIDs.contains(card.id)
                            Button {
                                toggle(card)
                            } label: {
                                HStack(spacing: 13) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                                            .fill(isSelected ? CM.purple : CM.surfaceRaised)
                                            .frame(width: 38, height: 38)
                                        if isSelected {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundStyle(CM.background)
                                        } else {
                                            Circle()
                                                .stroke(CM.muted.opacity(0.7), lineWidth: 1.4)
                                                .frame(width: 16, height: 16)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(card.front)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(CM.white)
                                            .lineLimit(1)
                                        Text(card.back)
                                            .font(.system(size: 13))
                                            .foregroundStyle(CM.muted)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(CM.muted.opacity(0.7))
                                }
                                .padding(.horizontal, 14)
                                .frame(minHeight: 68)
                                .background(isSelected ? CM.surfaceRaised : CM.surface, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                                        .stroke(isSelected ? CM.purple.opacity(0.55) : CM.border.opacity(0.55), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 8)
                            .animation(.easeOut(duration: 0.35).delay(Double(min(index, 8)) * 0.035), value: appeared)
                        }
                    }
                    .padding(.bottom, 18)
                }
            }
        }
        .padding(.horizontal, 22)
        .background(CM.background.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.left")
                        Text("В меню")
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(CM.lavender)
                }
            }
        }
        .toolbarBackground(CM.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .onAppear { appeared = true }
        .sheet(isPresented: $editing) {
            NavigationStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Каждая карточка — с новой строки:")
                        .font(.system(size: 14))
                        .foregroundStyle(CM.muted)
                    Text("слово/перевод/примечание")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(CM.lavender)
                    TextEditor(text: $draft)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .background(CM.surface, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(CM.white)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
                .padding(20)
                .background(CM.background.ignoresSafeArea())
                .navigationTitle("Редактирование")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Отмена") { editing = false }
                            .foregroundStyle(CM.muted)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Сохранить") {
                            let newCards = parse(draft)
                            let oldSelection = selectedIDs
                            selected = newCards
                                .filter { oldSelection.contains($0.id) }
                                .map(\.id)
                                .joined(separator: "\n")
                            base = draft
                            editing = false
                        }
                        .foregroundStyle(CM.lavender)
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private func statTile(value: String, title: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(CM.white)
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(CM.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 17)
        .frame(height: 82)
        .background(CM.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(CM.border.opacity(0.55), lineWidth: 1)
        }
    }

    private func toggle(_ card: Card) {
        var updated = selectedIDs
        if updated.contains(card.id) {
            updated.remove(card.id)
        } else {
            updated.insert(card.id)
        }

        withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
            selected = cards.filter { updated.contains($0.id) }
                .map(\.id)
                .joined(separator: "\n")
        }
    }
}

// MARK: - Study

struct StudyView: View {
    @State private var queue: [Card]
    @State private var totalCount: Int
    @State private var flipped = false
    @State private var drag: CGFloat = 0
    @State private var completed = false
    @State private var completionAppeared = false
    @Environment(\.dismiss) private var dismiss

    init(queue: [Card]) {
        _queue = State(initialValue: queue)
        _totalCount = State(initialValue: queue.count)
    }

    var body: some View {
        ZStack {
            CM.background.ignoresSafeArea()

            if completed {
                completionScreen
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            } else {
                studyScreen
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.62, dampingFraction: 0.86), value: completed)
        .statusBarHidden(false)
    }

    private var studyScreen: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                        Text("Выйти")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundStyle(CM.muted)
                    .padding(.vertical, 10)
                }

                Spacer()

                Text("\(max(totalCount - queue.count, 0)) / \(totalCount)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(CM.muted)
            }
            .padding(.top, 8)

            GeometryReader { geometry in
                Capsule()
                    .fill(CM.surfaceRaised)
                    .frame(height: 3)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [CM.lavender, CM.purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progress)
                    }
            }
            .frame(height: 3)
            .padding(.top, 8)

            Spacer(minLength: 24)

            if let card = queue.first {
                cardView(card)
                    .frame(maxWidth: .infinity)
                    .frame(height: 330)
                    .padding(.horizontal, 8)
                    .offset(x: drag * 0.12, y: drag)
                    .rotationEffect(.degrees(Double(drag) / 34.0))
                    .scaleEffect(1.0 - min(abs(Double(drag)) / 1800.0, 0.045))
                    .opacity(1.0 - min(abs(Double(drag)) / 650.0, 0.22))
                    .gesture(cardGesture)
                    .animation(.spring(response: 0.42, dampingFraction: 0.78), value: flipped)
                    .id(card.id)
                    .transition(.asymmetric(
                        insertion: .offset(y: 35).combined(with: .opacity),
                        removal: .offset(y: drag < 0 ? -170 : 170).combined(with: .opacity)
                    ))
            }

            Spacer(minLength: 24)

            VStack(spacing: 9) {
                Text("Коснись карточки, чтобы перевернуть")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(CM.muted)
                HStack(spacing: 22) {
                    hint("arrow.up", "Знаю")
                    Circle().fill(CM.border).frame(width: 3, height: 3)
                    hint("arrow.down", "Повторить")
                }
            }
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 24)
    }

    private func cardView(_ card: Card) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(CM.surface)
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(CM.border, lineWidth: 1)

            VStack(spacing: 18) {
                Text(flipped ? "ПЕРЕВОД" : "КАРТОЧКА")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(3)
                    .foregroundStyle(CM.muted)

                Text(flipped ? card.back : card.front)
                    .font(.system(size: 34, weight: .semibold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(CM.white)
                    .minimumScaleFactor(0.65)
                    .lineLimit(4)
                    .contentTransition(.numericText())

                if flipped && !card.note.isEmpty {
                    Text(card.note)
                        .font(.system(size: 15))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(CM.muted)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Rectangle()
                    .fill(CM.purple.opacity(0.65))
                    .frame(width: 34, height: 2)
                    .clipShape(Capsule())
                    .padding(.top, 3)
            }
            .padding(28)
        }
        .shadow(color: CM.purple.opacity(0.09), radius: 30, y: 12)
        .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .onTapGesture {
            withAnimation(.spring(response: 0.48, dampingFraction: 0.72)) {
                flipped.toggle()
            }
        }
    }

    private var cardGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard abs(value.translation.height) > abs(value.translation.width) else { return }
                drag = value.translation.height
            }
            .onEnded { value in
                let vertical = value.translation.height
                guard abs(vertical) > 85,
                      abs(vertical) > abs(value.translation.width) else {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) {
                        drag = 0
                    }
                    return
                }
                moveCard(up: vertical < 0)
            }
    }

    private func moveCard(up: Bool) {
        guard let current = queue.first else { return }
        let remaining = Array(queue.dropFirst())
        var next = remaining

        // Вверх — слово изучено. Вниз — вернуть его в конец очереди.
        if !up { next.append(current) }

        if next.isEmpty {
            withAnimation(.spring(response: 0.62, dampingFraction: 0.86)) {
                drag = up ? -520 : 520
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.spring(response: 0.62, dampingFraction: 0.86)) {
                    completed = true
                    completionAppeared = true
                }
            }
        } else {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                queue = next
                flipped = false
                drag = 0
            }
        }
    }

    private var progress: CGFloat {
        // Индикатор показывает долю карточек, оставшихся в текущем проходе.
        guard !queue.isEmpty else { return 1 }
        return CGFloat(max(totalCount - queue.count, 0)) / CGFloat(max(totalCount, 1))
    }

    private func hint(_ symbol: String, _ title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
            Text(title)
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundStyle(CM.muted)
    }

    private var completionScreen: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .stroke(CM.purple.opacity(0.13), lineWidth: 18)
                    .frame(width: 158, height: 158)
                Circle()
                    .stroke(CM.purple.opacity(0.45), lineWidth: 1)
                    .frame(width: 136, height: 136)
                Image(systemName: "checkmark")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(CM.lavender)
                    .scaleEffect(completionAppeared ? 1 : 0.45)
                    .rotationEffect(.degrees(completionAppeared ? 0 : -35))
                    .animation(.spring(response: 0.75, dampingFraction: 0.58).delay(0.12), value: completionAppeared)
            }
            .padding(.bottom, 36)

            Text("Так держать!!!")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(CM.white)
                .padding(.bottom, 10)
                .opacity(completionAppeared ? 1 : 0)
                .offset(y: completionAppeared ? 0 : 14)
                .animation(.easeOut(duration: 0.55).delay(0.2), value: completionAppeared)

            Text("Сессия завершена. Отличная работа!")
                .font(.system(size: 16))
                .foregroundStyle(CM.muted)
                .opacity(completionAppeared ? 1 : 0)
                .animation(.easeOut(duration: 0.55).delay(0.32), value: completionAppeared)

            Spacer()

            Button {
                dismiss()
            } label: {
                HStack(spacing: 11) {
                    Image(systemName: "arrow.left")
                    Text("Вернуться в меню")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.bottom, 18)
            .opacity(completionAppeared ? 1 : 0)
            .offset(y: completionAppeared ? 0 : 18)
            .animation(.easeOut(duration: 0.55).delay(0.42), value: completionAppeared)
        }
        .padding(.horizontal, 28)
        .padding(.top, 30)
    }
}
