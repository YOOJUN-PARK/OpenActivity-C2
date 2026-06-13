//
//  ContentView.swift
//  C1
//
//  Created by YOOJUN PARK on 3/24/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    
    @Environment(\.colorScheme) var scheme // for DarkMode
    @Environment(\.modelContext) private var modelContext
    
    // 전체 ActivityData -> allActivities
    @Query private var allActivities: [ActivityData]
    @Query private var user: [UserData]
    
    // 현재 Filtered 된 Tag 정보
    @State private var selectedTimeSlot: TimeSlot = .all
    @State private var selectedTag: Tag? = nil
    
    
    // Filter로 selected 된 ActivityData -> filterdActivities
    var filterdActivities: [ActivityData] {
        // searchField filter
        let searchedActivities = searchText.isEmpty ? allActivities : allActivities.filter({$0.imageTitle.contains(searchText)})
        
        if selectedTimeSlot == .all { // TimeSlot filter
            if let selectedTag { // Tag filter
                return searchedActivities.filter({$0.tag == selectedTag})
            } else {
                return searchedActivities
            }
        } else { // TimeSlot filter
            if let selectedTag { // Tag filter
                return searchedActivities.filter({$0.timeSlot == selectedTimeSlot}).filter({$0.tag == selectedTag})
            } else {
                return searchedActivities.filter({$0.timeSlot == selectedTimeSlot})
            }
        }
    }
    
    // State For other View
    @State private var showingUserInfo = false
    @State private var showingAddData = false
    
    // Field For Search
    @State private var searchText: String = ""
    
    var body: some View {
        NavigationStack { // For NavigationLink
            
            // 상단 View, Filter, CardView를 구성하는 Stack
            VStack {
                // 상단 View
                HStack {
                    LogoTitle()
                    Spacer()
                    ProfileButton(userImage: user.first?.userImage) { showingUserInfo.toggle() }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 1)
                
                // Filter Scroll View
                HStack {
                    // TimeSlot Button
                    SegmentFilterButton(selectedTimeSlot: $selectedTimeSlot)
                    
                    // Filter의 계층을 나누는 수직 Bar
                    Rectangle()
                        .fill(Color(.systemGray2))
                        .frame(width: 1.5, height: 24)
                    
                    // Tag Scroll Button
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 9) {
                            ForEach(Tag.allCases, id: \.self) { tag in
                                FilterButton(text: tag.rawValue, icon: tag.iconName, isSelected: tag == selectedTag) {
                                    // selectedTag가 바뀔 때, selectedTag와 연관된 View들을 다시 계산하여 반환
                                    withAnimation(.easeInOut(duration: 0.5)) {
                                        if selectedTag == tag {
                                            selectedTag = nil
                                        } else {
                                            selectedTag = tag
                                        }
                                    } // withAnimation
                                }
                            }
                        }
                    }
                    .mask( // Filter의 Fading 효과
                        HStack(spacing: 0) {
                            
                            Rectangle().fill(Color.black)
                            
                            LinearGradient(
                                colors: [.black, .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: 24)
                        }
                    )
                }
                .padding(.leading, 15)
                .padding(.bottom, 1)
                
                // ActivityCard View
                ZStack {
                    // Background Color
                    if scheme == .light {
                        Color(.white).cornerRadius(30).ignoresSafeArea()
                    } else {
                        Color(.systemGray6).cornerRadius(30).ignoresSafeArea()
                    }
                    
                    // filterdActivities 위한 Card View
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 20) {
                            ForEach(filterdActivities.reversed()) { activityData in
                                
                                // NavigationLink로 ActivityDetailView 연결
                                NavigationLink(destination: ActivityDetailView(activityData: activityData)) {
                                    ActivityCard(activityData: activityData)
                                }
                                .buttonStyle(ActivityCard.CardButtonStyle())
                                
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 20)
                }
                
            } // VStack for all Element
            .background(scheme == .light ? Color(.systemGray6) : .black)
            
            // User Info Sheet
            .sheet(isPresented: $showingUserInfo) {
                UserInfoView(
                    userData: user.first,
                    userName: user.first?.userName ?? "",
                    userImage: user.first?.userImage
                )
                .presentationDragIndicator(.visible)
                .presentationDetents([.fraction(0.45), .large])
            }
            // AddData Sheet
            .sheet(isPresented: $showingAddData) {
                AddActivityView()
            }
            
            // 하단 ToolBar 모음
            .toolbar(.hidden, for: .navigationBar) // 상단 navigation 제거
            .searchable(text: $searchText, prompt: "검색") // search Field
            .toolbar {
                DefaultToolbarItem(kind: .search, placement: .bottomBar) // search Button
                ToolbarSpacer(.flexible, placement: .bottomBar)
                ToolbarItem(placement: .bottomBar) { // AddData Button
                    Button(action: { showingAddData.toggle() }) {
                        Image(systemName: "plus")
                            .foregroundStyle(Color.blue)
                            .fontWeight(.semibold)
                    }
                }
            }
            
        } // NavigationStack
        .onAppear { // userInfo에 initial 값 부여
            if user.isEmpty {
                let defaultUser = UserData(userName: "YOOJUN", userImage: nil)
                modelContext.insert(defaultUser)
                try? modelContext.save()
            }
        }
        
    } // body
    
}

#Preview {
    ContentView()
}
