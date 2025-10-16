//
//  FirstViewController.swift
//  pro_final
//
//  Created by 이채영 on 5/28/25.
//  일기 하나쓰기

import UIKit

class FirstViewController: UIViewController {
    
    @IBOutlet weak var dateLabel: UIDatePicker! //일기 날짜
    @IBOutlet weak var moodButtons: UIButton! //감정 버튼
    @IBOutlet weak var diaryTextView: UITextView! //일기 내용
    @IBOutlet weak var saveButton: UIButton! //하루일기 저장버튼
    
    let eotion = ["😃", "😡", "😢", "🤩", "💕"]
    
    override func viewDidLoad() {
        self.title = "일기쓰기"
        dateLabel.date = Date()
        //super.viewDidLoad()
    }
    
    // 저장버튼 눌렀을때 저장되었습니다 팝업 + 데이터
    @IBAction func saveDiary(_ sender: UIButton) {
        let selectedDate = dateLabel.date
        let diaryText = diaryTextView.text ?? ""
        let mood = moodButtons.title(for: .normal) ?? ""

        // 기분이 선택되지 않은 경우 저장 막기
        if mood == "기분" || mood.isEmpty {
            let alert = UIAlertController(title: "기분 선택", message: "기분을 입력해주세요!", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "확인", style: .default))
            present(alert, animated: true)
            return
        }

        // 일기 내용이 비어 있는 경우 저장 막기
        if diaryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let alert = UIAlertController(title: "내용 입력", message: "일기 내용을 입력해주세요!", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "확인", style: .default))
            present(alert, animated: true)
            return
        }

        // 이미 있는 일기면 업데이트, 아니면 삽입
        if DiaryCoreDataManager.shared.fetchDiary(for: selectedDate) != nil {
            DiaryCoreDataManager.shared.updateDiary(for: selectedDate, text: diaryText, mood: mood)
        } else {
            DiaryCoreDataManager.shared.insertDiary(date: selectedDate, text: diaryText, mood: mood)
        }

        let alert = UIAlertController(title: "완료", message: "저장되었습니다!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "확인", style: .default, handler: { _ in
            self.moodButtons.setTitle("기분", for: .normal)
            self.diaryTextView.text = ""
            self.dateLabel.date = Date()
        }))
        present(alert, animated: true)
    }

    
    // 기분버튼 눌렀을때
    @IBAction func moodSelected(_ sender: UIButton) {
        let alert = UIAlertController(title: "오늘 기분은?", message: nil, preferredStyle: .actionSheet)
        
        for mood in eotion {
            alert.addAction(UIAlertAction(title: mood, style: .default, handler: { _ in
                self.moodButtons.setTitle(mood, for: .normal)
            }))
        }
        
        alert.addAction(UIAlertAction(title: "취소", style: .cancel))
        
        present(alert, animated: true)
    }
}
