//
//  DiaryDetailViewController.swift
//  pro_final
//
//  Created by 이채영 on 6/9/25.
//

import UIKit

class DiaryDetailViewController: UIViewController {
    
    var mood: String = ""       //감정 이모티콘
    var text: String = ""       // 일기 내용
    var dateString: String = "" // 예: "24.1.12"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        fetchDiaryData()
        setupLayout()
    }

    // 일기 불러오기
    func fetchDiaryData() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yy.MM.dd"

        if let selectedDate = formatter.date(from: dateString) {
            if let diaryEntry = DiaryCoreDataManager.shared.fetchDiary(for: selectedDate) {
                self.mood = diaryEntry.mood
                self.text = diaryEntry.text
            } else {
                self.mood = "❌"
                self.text = ""  // 일기 없으면 빈 문자열로 처리
            }
        }
    }

    // 레이아웃 설정
    func setupLayout() {
        let dateLabel = UILabel() //날짜 레이아웃
        dateLabel.text = dateString
        dateLabel.font = .boldSystemFont(ofSize: 20)
        dateLabel.textAlignment = .left

        let moodLabel = UILabel() //감정 레이아웃
        moodLabel.text = mood
        moodLabel.font = .systemFont(ofSize: 28)
        moodLabel.textAlignment = .right

        let topStack = UIStackView(arrangedSubviews: [dateLabel, moodLabel])
        topStack.axis = .horizontal
        topStack.distribution = .equalSpacing

        let textLabel = UILabel() //일기 텍스트 레이아웃
        textLabel.text = text.isEmpty ? "작성된 내용이 없습니다" : text
        textLabel.font = .systemFont(ofSize: 17)
        textLabel.numberOfLines = 0
        textLabel.textAlignment = .left
        textLabel.textColor = text.isEmpty ? .secondaryLabel : .label

        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        mainStack.addArrangedSubview(topStack)
        mainStack.addArrangedSubview(textLabel)

        // 일기가 있으면 삭제하기 버튼 추가하기
        if !text.isEmpty {
            let spacerView = UIView()
            spacerView.translatesAutoresizingMaskIntoConstraints = false
            spacerView.heightAnchor.constraint(equalToConstant: 20).isActive = true
            mainStack.addArrangedSubview(spacerView)

            let deleteButton = UIButton(type: .system)
            deleteButton.setTitle("일기 삭제하기", for: .normal)
            deleteButton.setTitleColor(.systemRed, for: .normal)
            deleteButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
            deleteButton.addTarget(self, action: #selector(deleteDiary), for: .touchUpInside)
            mainStack.addArrangedSubview(deleteButton)
        }

        view.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mainStack.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -20)
        ])
    }

    // 삭제 로직
    @objc func deleteDiary() {
        let alert = UIAlertController(title: "삭제 확인", message: "정말 이 일기를 삭제하시겠습니까?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "삭제", style: .destructive, handler: { _ in
            let formatter = DateFormatter()
            formatter.dateFormat = "yy.MM.dd"
            if let selectedDate = formatter.date(from: self.dateString) {
                DiaryCoreDataManager.shared.deleteDiary(for: selectedDate)
                NotificationCenter.default.post(name: Notification.Name("DiaryDeleted"), object: nil)
                
                let doneAlert = UIAlertController(title: nil, message: "일기 삭제가 완료되었습니다", preferredStyle: .alert)
                doneAlert.addAction(UIAlertAction(title: "확인", style: .default, handler: { _ in
                    self.navigationController?.popViewController(animated: true)
                }))
                self.present(doneAlert, animated: true)
                
            }
        }))
        
        alert.addAction(UIAlertAction(title: "취소", style: .cancel))
        present(alert, animated: true)
    }

}
