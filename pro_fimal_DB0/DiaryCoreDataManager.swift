//
//  DiaryCoreDataManager.swift
//  pro_final_DB0
//
//  Created by 이채영 on 6/11/25.
//

import Foundation
import CoreData
import UIKit

class DiaryCoreDataManager {
    static let shared = DiaryCoreDataManager()

    let context: NSManagedObjectContext

    private init() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("AppDelegate 가져오기 실패")
        }
        context = appDelegate.persistentContainer.viewContext
    }

    // 일기 저장
    func insertDiary(date: Date, text: String, mood: String) {
        let diary = NSEntityDescription.insertNewObject(forEntityName: "Diary", into: context)
        diary.setValue(date, forKey: "date")
        diary.setValue(text, forKey: "text")
        diary.setValue(mood, forKey: "mood")

        do {
            try context.save()
            print("데이터 저장 완")
        } catch {
            print("저장 안됨: \(error)")
        }
    }

    // 특정 날짜의 일기 가져오기 (시분초 무시하고 '일' 단위 범위 비교)
    func fetchDiary(for date: Date) -> (text: String, mood: String)? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return nil }

        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Diary")
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1

        do {
            if let result = try context.fetch(request).first as? NSManagedObject {
                let text = result.value(forKey: "text") as? String ?? ""
                let mood = result.value(forKey: "mood") as? String ?? ""
                return (text, mood)
            }
        } catch {
            print("Core Data 조회 실패: \(error)")
        }
        return nil
    }

    // 저장된 모든 일기 날짜만 가져오기
    func fetchDiaryDates() -> [Date] {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Diary")
        request.resultType = .dictionaryResultType
        request.propertiesToFetch = ["date"]
        request.returnsDistinctResults = true

        var dates: [Date] = []

        do {
            if let results = try context.fetch(request) as? [[String: Any]] {
                let calendar = Calendar.current
                for result in results {
                    if let date = result["date"] as? Date {
                        let justDate = calendar.startOfDay(for: date)
                        dates.append(justDate)
                    }
                }
            }
        } catch {
            print("날짜 목록 조회 실패: \(error)")
        }

        // 중복 제거
        let uniqueDates = Array(Set(dates))
        return uniqueDates.sorted()
    }

    
    func fetchDiaryMoods(forYear year: Int, month: Int) -> [Date: String] {
        let calendar = Calendar.current
        var result: [Date: String] = [:]

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1

        guard let startOfMonth = calendar.date(from: components),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            return result
        }

        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Diary")
        request.predicate = NSPredicate(format: "date >= %@ AND date <= %@", startOfMonth as NSDate, endOfMonth as NSDate)

        do {
            if let diaries = try context.fetch(request) as? [NSManagedObject] {
                for diary in diaries {
                    if let date = diary.value(forKey: "date") as? Date,
                       let mood = diary.value(forKey: "mood") as? String {
                        let justDate = calendar.startOfDay(for: date)
                        result[justDate] = mood  // 여기서 mood는 이모티콘 문자열
                    }
                }
            }
        } catch {
            print("월별 감정 데이터 조회 실패: \(error)")
        }

        return result
    }
    
    func updateDiary(for date: Date, text: String, mood: String) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }

        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "Diary")
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1

        do {
            if let result = try context.fetch(request).first as? NSManagedObject {
                result.setValue(text, forKey: "text")
                result.setValue(mood, forKey: "mood")
                try context.save()
                print("일기 업데이트 완료")
            } else {
                print("해당 날짜의 일기를 찾을 수 없습니다")
            }
        } catch {
            print("일기 업데이트 실패: \(error)")
        }
    }
    
    func deleteDiary(for date: Date) {
        let request = Diary.fetchRequest()
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)

        do {
            let diaries = try context.fetch(request)
            for diary in diaries {
                context.delete(diary)
            }
            try context.save()
        } catch {
            print("일기 삭제 실패: \(error.localizedDescription)")
        }
    }

}
