//
//  AddActivityView.swift
//  C2
//
//  Created by YOOJUN PARK on 4/15/26.
//

import SwiftUI
import SwiftData

struct AddActivityView: View {
    @Environment(\.colorScheme) var scheme
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @FocusState private var fieldIsFocused: Bool // 키보드 감지
    
    @Query private var user: [UserData]
    // activityData Model의 파라미터
    @State var activityData: ActivityData? = nil // 기존 activityData 수정 시, 원본 접근을 위해
    @State var timeSlot: TimeSlot = .morning
    @State var tag: Tag = .tennis
    @State var imageTitle: String = ""
    @State var imageDescription: String = ""
    @State var imageData: [Data] = []
    
    var body: some View {
        NavigationStack {
            // Form - Section 구조로 입력 Field 구분
            Form {
                // Input Image
                Section() {
                    VStack {
                        // 선택된 사진 미리보기
                        if !imageData.isEmpty {
                            TabView {
                                ForEach(0..<imageData.count, id: \.self) { index in
                                    if let uiImage = UIImage(data: imageData[index]) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                    }
                                }
                            }
                            .frame(height: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 13))
                            .tabViewStyle(.page(indexDisplayMode: .automatic))
                            
                            // 선택된 사진 지우기 버튼
                            Button(role: .destructive, action: {
                                withAnimation { imageData = [] }
                            }) {
                                Label("사진 모두 지우기", systemImage: "trash")
                                    .font(.headline)
                                    .foregroundStyle(.red)
                                    .padding(.vertical, 14)
                                    .padding(.horizontal, 18)
                                    .background(Color.red.opacity(0.2))
                                    .cornerRadius(20)
                                    .padding(.vertical, 5)
                            }
                            .buttonStyle(.plain)
                        }
                        // 새 이미지 선택
                        else {
                            PhotoPicker(imageData: $imageData)
                                .foregroundStyle(.blue)
                                .buttonStyle(.plain)
                            Text("다양한 Activity 사진을 선택하세요.")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.top, 1)
                        }
                    }
                    .frame(maxWidth: .infinity) // Section 내 가운데 정렬을 위해, VStack 너비 확장
                    
                    // Vision -> Tag 자동 선택
                    .task(id: imageData) {
                        guard let image = imageData.first else { return }
                        let result = await imageClassification(imageData: image)
                        
                        if let timeSlot = result.timeSlot {
                            self.timeSlot = timeSlot
                        }
                        if let tag = result.tag {
                            self.tag = tag
                        }
                    }
                } // Image
                
                Section("제목") {
                    TextField("어떤 활동을 하셨나요?", text: $imageTitle)
                        .focused($fieldIsFocused)
                        .onSubmit {
                            fieldIsFocused.toggle()
                        }
                }
                Section("내용") {
                    TextField("자세한 내용을 기록해보세요.", text: $imageDescription)
                        .focused($fieldIsFocused)
                        .onSubmit {
                            fieldIsFocused.toggle()
                        }
                }
                
                Section("태그") {
                    Picker("시간대", selection: $timeSlot) {
                        ForEach(TimeSlot.selectableCases, id: \.self) { eachTimeSlot in
                            Text(eachTimeSlot.rawValue).tag(eachTimeSlot)
                        }
                    }
                    
                    Picker("종목", selection: $tag) {
                        ForEach(Tag.allCases, id: \.self) { eachTag in
                            Text(eachTag.rawValue).tag(eachTag)
                        }
                    }
                }
            }
            
            //            .onTapGesture {
            //                hideKeyboard()
            //            }
            
            .navigationTitle(activityData == nil ? "Activity 추가하기" : "Activity 수정하기")
            .navigationBarTitleDisplayMode(.inline)
            
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("취소") { dismiss() }
                        .fontWeight(.bold)
                        .foregroundStyle(.red.opacity(0.7))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("저장") {
                        // 기존 activityData를 수정할 때,
                        if let activityData = activityData {
                            activityData.authorName = user.first?.userName ?? ""
                            activityData.authorImage = user.first?.userImage
                            
                            activityData.timeSlot = timeSlot
                            activityData.tag = tag
                            activityData.imageTitle = imageTitle
                            activityData.imageDescription = imageDescription
                            activityData.imageData = imageData
                            
                            try? modelContext.save()
                            dismiss()
                        }
                        // 새 activityData를 추가할 때
                         else {
                            let newActivityData = ActivityData(authorName: user.first?.userName ?? "", authorImage: user.first?.userImage ,timeSlot: timeSlot, tag: tag, imageTitle: imageTitle, imageDescription: imageDescription, imageData: imageData)
                            modelContext.insert(newActivityData)
                            try? modelContext.save()
                            dismiss()
                        }
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(imageTitle.isEmpty || imageData.isEmpty ? .gray : .blue)
                    .disabled(imageTitle.isEmpty || imageData.isEmpty)
                }
            } // toolbar
        } // NavigationStack
        .interactiveDismissDisabled(true)
    }
}

#Preview {
    AddActivityView()
}
