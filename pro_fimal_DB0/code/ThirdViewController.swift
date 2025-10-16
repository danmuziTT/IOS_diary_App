//
//  ThirdViewController.swift
//  pro_final
//
//  Created by 이채영 on 5/29/25.
// 일기 1달 결산하기

import UIKit

class ThirdViewController: UIViewController {
    
    @IBOutlet weak var prevBtn: UIButton!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var monthLabel: UILabel!
    
    @IBOutlet weak var monthSummary: UILabel!        // 1달 내역 (예: 15/30)
    @IBOutlet weak var monthSummaryEmoji: UILabel!   // 감정 요약 이모지

    @IBOutlet weak var happyDaySum: UILabel!         // 😃
    @IBOutlet weak var madDaySum: UILabel!           // 😡
    @IBOutlet weak var sadDaySum: UILabel!           // 😢
    @IBOutlet weak var awsomeDaySum: UILabel!        // 🤩
    @IBOutlet weak var loveDaySum: UILabel!          // 💕

    var currentDate = Date()
    let calendar = Calendar.current
    
    // 날짜별 이모티콘 감정 데이터 저장
    var emotionData: [Date: String] = [:]

    override func viewDidLoad() {
        self.title = "일기결산"
        super.viewDidLoad()
        loadEmotionDataFromCoreData()
        updateUI()
    }

    func updateUI() {
        updateMonthLabel()
        updateMonthSummary()
        updateEmojiSummary()
        updateEmotionCounts()
    }

    func updateMonthLabel() {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월"
        monthLabel.text = formatter.string(from: currentDate)
    }

    //1달 일기 업데이트 요약
    func updateMonthSummary() {
        guard let range = calendar.range(of: .day, in: .month, for: currentDate) else { return }
        let totalDays = range.count

        let usedDays = emotionData.keys.filter {
            calendar.isDate($0, equalTo: currentDate, toGranularity: .month)
        }.count

        monthSummary.text = "\(usedDays)/\(totalDays)"
    }
    
    //총 일기 개수 업데이트
    func updateEmojiSummary() {
        guard let range = calendar.range(of: .day, in: .month, for: currentDate) else { return }
        let totalDays = range.count

        let usedDays = emotionData.keys.filter {
            calendar.isDate($0, equalTo: currentDate, toGranularity: .month)
        }.count

        let percentage = Double(usedDays) / Double(totalDays)
        monthSummaryEmoji.text = percentage >= 0.5 ? "👍" : "🫠"
    }

    //특정 감정 이모티콘 개수 업데이트
    func updateEmotionCounts() {
        let currentMonthData = emotionData.filter {
            calendar.isDate($0.key, equalTo: currentDate, toGranularity: .month)
        }

        // 이모티콘별 개수 계산
        var happyCount = 0
        var madCount = 0
        var sadCount = 0
        var awsomeCount = 0
        var loveCount = 0

        for mood in currentMonthData.values {
            switch mood {
            case "😃": happyCount += 1
            case "😡": madCount += 1
            case "😢": sadCount += 1
            case "🤩": awsomeCount += 1
            case "💕": loveCount += 1
            default: break
            }
        }

        happyDaySum.text = "\(happyCount)"
        madDaySum.text = "\(madCount)"
        sadDaySum.text = "\(sadCount)"
        awsomeDaySum.text = "\(awsomeCount)"
        loveDaySum.text = "\(loveCount)"
    }


    //1달 전으로 이동
    @IBAction func prevBtnTapped(_ sender: UIButton) {
        if let newDate = calendar.date(byAdding: .month, value: -1, to: currentDate) {
            currentDate = newDate
            loadEmotionDataFromCoreData()
            updateUI()
        }
    }

    //1달 후로 이동
    @IBAction func nextBtnTapped(_ sender: UIButton) {
        if let newDate = calendar.date(byAdding: .month, value: 1, to: currentDate) {
            currentDate = newDate
            loadEmotionDataFromCoreData()
            updateUI()
        }
    }

    // Core Data에서 해당 월 일기 이모티콘 감정 데이터 불러오기
    func loadEmotionDataFromCoreData() {
        let year = calendar.component(.year, from: currentDate)
        let month = calendar.component(.month, from: currentDate)
        emotionData = DiaryCoreDataManager.shared.fetchDiaryMoods(forYear: year, month: month)
    }
}
