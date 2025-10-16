//
//  SecondViewController.swift
//  pro_final
//
//  Created by 이채영 on 5/28/25.
//

import UIKit

class SecondViewController: UIViewController, UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {

    let calendarView = UICalendarView()
    var diaryDates: [Date] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "1달일기"

        //일기가 있으면 새롭게 무언가가 나타나게 하도록 하는 달력 코드
        calendarView.delegate = self
        calendarView.selectionBehavior = UICalendarSelectionSingleDate(delegate: self)
        calendarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(calendarView)

        NSLayoutConstraint.activate([
            calendarView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            calendarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            calendarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            calendarView.heightAnchor.constraint(equalToConstant: 500)
        ])
        
        // 삭제 알림 옵저버 등록
        //NotificationCenter.default.addObserver(self, selector: #selector(diaryDeletedNotification), name: Notification.Name("DiaryDeleted"), object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadDiaryDates() //뷰 나타날때마다 다시 달력 리로드
    }
    
    @objc func diaryDeletedNotification() {
        DispatchQueue.main.async {
            self.reloadDiaryDates()//일기 삭제되면 다시 달력 리로드
        }
    }


    // 일기 날짜 배열 갱신 및 달력에 표시
    func reloadDiaryDates() {
        diaryDates = DiaryCoreDataManager.shared.fetchDiaryDates()
        let dateComponentsArray = diaryDates.map { date -> DateComponents in
            return Calendar.current.dateComponents([.year, .month, .day], from: date)
        }
        calendarView.reloadDecorations(forDateComponents: dateComponentsArray, animated: true)
    }


        //특정날짜 일기 달력 불러오기
    func loadDiaryEntry(for date: Date) -> (text: String, mood: String)? {
        return DiaryCoreDataManager.shared.fetchDiary(for: date)
    }

    //달력 클릭 시 특정 날짜 일기 나오게 디테일 뷰로 데이터 전달
    func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
        guard let selectedDate = dateComponents?.date else { return }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: selectedDate)

        let calendar = Calendar.current
        if diaryDates.contains(where: { calendar.isDate($0, inSameDayAs: selectedDate) }),
           let entry = loadDiaryEntry(for: selectedDate) {

            let detailVC = DiaryDetailViewController()
            detailVC.mood = entry.mood
            detailVC.text = entry.text
            detailVC.dateString = dateString

            if let sheet = detailVC.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
            present(detailVC, animated: true)
        } else {
            let detailVC = DiaryDetailViewController()
            detailVC.mood = "❌"
            detailVC.text = "작성된 내용이 없습니다"
            detailVC.dateString = dateString

            if let sheet = detailVC.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
            present(detailVC, animated: true)
        }
    }

    func calendarView(_ calendarView: UICalendarView, decorationFor dateComponents: DateComponents) -> UICalendarView.Decoration? {
        guard let date = dateComponents.date else { return nil }
        let calendar = Calendar.current
        let targetDate = calendar.startOfDay(for: date)

        if diaryDates.contains(where: { calendar.startOfDay(for: $0) == targetDate }) {
            return .default(color: .systemPink)
        }
        return nil
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("DiaryDeleted"), object: nil)
    }
}
