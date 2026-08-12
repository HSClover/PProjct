import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct MainDashboardView: View {
    @State private var settings = ScanSettings()
    @State private var isShowingCamera = false
    
    // 사진 저장 임시 큐 및 드래그 제어를 위한 상태 변수들
    @State private var scannedPages: [ScannedPage] = []
    @State private var selectedPageID: UUID? = nil
    @State private var draggedPage: ScannedPage? = nil
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var extractedText: String = ""
    @State private var isProcessing: Bool = false
    
    // 현재 상단 대형 미리보기에 보여줄 이미지 선택 로직
    private var currentPreviewImage: UIImage? {
        if let selectedID = selectedPageID,
           let page = scannedPages.first(where: { $0.id == selectedID }) {
            return page.image
        }
        return scannedPages.first?.image
    }
    
    var body: some View {
        NavigationSplitView {
            Form {
                Section(header: Text("작업 모드")) {
                    Toggle("온디바이스 연산 (오프라인)", isOn: $settings.isOnDeviceMode)
                    
                    // 왼쪽에 제목, 오른쪽에 버튼 배치 (HStack)
                    HStack {
                        Text("원본 글씨체")
                        Spacer()
                        Picker("원본 글씨체", selection: $settings.handwritingMode) {
                            ForEach(HandwritingMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden() // 기본 라벨 숨김
                        .frame(maxWidth: 160) // 우측 버튼의 크기 제한
                    }
                    
                    if settings.handwritingMode == .replaceWithFont {
                        Picker("적용할 폰트 선택", selection: $settings.selectedFont) {
                            ForEach(settings.availableFonts, id: \.self) { fontName in
                                Text(fontName).tag(fontName)
                            }
                        }
                        .pickerStyle(.menu)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .animation(.easeInOut, value: settings.handwritingMode)
                
                Section(header: Text("이미지 전처리")) {
                    Toggle("공책 선 제거 (자동)", isOn: $settings.removeLines)
                }
                
                Section(header: Text("내보내기 옵션")) {
                    Picker("저장 형식", selection: $settings.format) {
                        ForEach(ExportFormat.allCases) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("변환 설정")
            
        } detail: {
            VStack(spacing: 15) {
                // [위쪽] 선택된 사진의 대형 미리보기 영역
                if let previewImage = currentPreviewImage {
                    VStack {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 280)
                            .cornerRadius(12)
                            .shadow(radius: 6)
                            .padding(.top, 10)
                        
                        Text("미리보기 영역")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                } else {
                    ContentUnavailableView(
                        "필기 분석 준비 완료",
                        systemImage: "doc.text.viewfinder",
                        description: Text("연속 스캔 또는 사진첩 파일 선택을 통해 문서를 추가해 주세요.")
                    )
                }
                
                // OCR 변환 결과 및 내보내기 영역
                if !extractedText.isEmpty {
                    VStack {
                        ScrollView {
                            Text(extractedText)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(10)
                                .padding(.horizontal)
                        }
                        .frame(maxHeight: 140)
                        
                        // 결과 텍스트 공유(내보내기) 버튼
                        ShareLink(item: extractedText, preview: SharePreview("추출된 텍스트", image: Image(systemName: "doc.text"))) {
                            Label("결과 텍스트 내보내기", systemImage: "square.and.arrow.up")
                                .font(.headline)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer()
                
                // [아래쪽] 적재된 사진 섬네일 리스트 (드래그 앤 드롭 정렬 및 탭 선택 지원)
                if !scannedPages.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text("스캔 대기열 (\(scannedPages.count)장) — 드래그하여 순서 변경")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.secondary)
                            Spacer()
                            Button("대기열 비우기", role: .destructive) {
                                scannedPages.removeAll()
                                selectedPageID = nil
                                extractedText = ""
                            }
                            .font(.caption)
                        }
                        .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(scannedPages) { page in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: page.image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 110)
                                            .cornerRadius(8)
                                            .clipped()
                                            // 현재 선택된 미리보기 대상인 경우 파란 테두리로 표시
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(selectedPageID == page.id || (selectedPageID == nil && page == scannedPages.first) ? Color.blue : Color.clear, lineWidth: 3)
                                            )
                                            .shadow(radius: 3)
                                            .onTapGesture {
                                                selectedPageID = page.id
                                            }
                                            // 드래그 시작 및 드롭 대상 영역 정의
                                            .onDrag {
                                                self.draggedPage = page
                                                return NSItemProvider(object: page.id.uuidString as NSString)
                                            }
                                            .onDrop(of: [UTType.text], delegate: DragRelocator(item: page, list: $scannedPages, current: $draggedPage))
                                        
                                        // 삭제 버튼
                                        Button(action: {
                                            if let index = scannedPages.firstIndex(where: { $0.id == page.id }) {
                                                scannedPages.remove(at: index)
                                                if selectedPageID == page.id {
                                                    selectedPageID = scannedPages.first?.id
                                                }
                                            }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                                .background(Circle().fill(Color.white))
                                                .font(.subheadline)
                                        }
                                        .offset(x: 4, y: -4)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }
                        .frame(height: 130)
                    }
                }
                
                // 하단 컨트롤 버튼 레이아웃
                HStack(spacing: 15) {
                    Button(action: {
                        isShowingCamera = true
                    }) {
                        Label("연속 스캔", systemImage: "camera.fill")
                            .font(.headline)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    PhotosPicker(selection: $selectedItems,
                                 matching: .images,
                                 photoLibrary: .shared()) {
                        Label("파일 선택", systemImage: "photo.stack")
                            .font(.headline)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    // iOS 17 경고를 해결한 oldValue 추가
                    .onChange(of: selectedItems) { oldValue, newItems in
                        Task {
                            for item in newItems {
                                if let data = try? await item.loadTransferable(type: Data.self),
                                   let image = UIImage(data: data) {
                                    let newPage = ScannedPage(image: image)
                                    scannedPages.append(newPage)
                                    if selectedPageID == nil {
                                        selectedPageID = newPage.id
                                    }
                                }
                            }
                            selectedItems.removeAll()
                        }
                    }
                    
                    if !scannedPages.isEmpty {
                        Button(action: {
                            Task {
                                isProcessing = true
                                
                                let targetID = selectedPageID ?? scannedPages.first?.id
                                if let targetPage = scannedPages.first(where: { $0.id == targetID }) {
                                    do {
                                        if settings.isOnDeviceMode {
                                            // 오프라인: 아이패드 자체 Vision 모델 사용
                                            extractedText = "온디바이스 텍스트 분석 중..."
                                            let result = try await OnDeviceService.extractText(from: targetPage.image)
                                            extractedText = result
                                        } else {
                                            // 온라인: FastAPI 백엔드 서버로 전송
                                            extractedText = "서버로 이미지 전송 중..."
                                            let result = try await NetworkService.uploadImage(targetPage.image)
                                            extractedText = "서버 응답:\n\(result)"
                                        }
                                    } catch {
                                        extractedText = "통신/분석 실패: \(error.localizedDescription)"
                                    }
                                }
                                isProcessing = false
                            }
                        }) {
                            if isProcessing {
                                ProgressView()
                                    .padding()
                                    .background(settings.isOnDeviceMode ? Color.green : Color.blue)
                                    .cornerRadius(10)
                            } else {
                                // 오프라인/온라인 상태에 따라 버튼 라벨과 색상이 자동으로 바뀜
                                Label(settings.isOnDeviceMode ? "온디바이스 변환" : "서버로 전송", systemImage: settings.isOnDeviceMode ? "text.viewfinder" : "network")
                                    .font(.headline)
                                    .padding()
                                    .background(settings.isOnDeviceMode ? Color.green : Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                    }
                }
                .padding(.bottom, 10)
            }
            .navigationTitle("스캔 및 변환 작업 공간")
            .sheet(isPresented: $isShowingCamera) {
                DocumentScannerView(scannedPages: $scannedPages)
            }
            // iOS 17 경고를 해결한 oldValue 추가
            .onChange(of: scannedPages) { oldValue, newPages in
                if selectedPageID == nil {
                    selectedPageID = newPages.first?.id
                }
            }
        }
    }
}

// MARK: - Drag & Drop 순서 변경 재배치용 델리게이트
struct DragRelocator: DropDelegate {
    let item: ScannedPage
    @Binding var list: [ScannedPage]
    @Binding var current: ScannedPage?

    func dropEntered(info: DropInfo) {
        guard let current = current else { return }
        if item.id != current.id {
            guard let from = list.firstIndex(where: { $0.id == current.id }),
                  let to = list.firstIndex(where: { $0.id == item.id }) else { return }
            
            if list[to].id != current.id {
                withAnimation {
                    list.move(fromOffsets: IndexSet(integer: from), toOffset: to > from ? to + 1 : to)
                }
            }
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        self.current = nil
        return true
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}