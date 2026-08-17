import SwiftUI
import PhotosUI
import UserNotifications

enum Language: String, Codable { case en, ru }
enum Currency: String, Codable, CaseIterable { case RUB, USD, EUR }

final class AppSettings: ObservableObject {
    @Published var language: Language { didSet { UserDefaults.standard.set(language.rawValue, forKey: "appLang") } }
    @Published var currency: Currency { didSet { UserDefaults.standard.set(currency.rawValue, forKey: "appCurrency") } }

    init() {
        language = Language(rawValue: UserDefaults.standard.string(forKey: "appLang") ?? "en") ?? .en
        currency = Currency(rawValue: UserDefaults.standard.string(forKey: "appCurrency") ?? "USD") ?? .USD
    }

    func text(_ key: String) -> String {
        let values: [String: (String, String)] = [
            "Devices Accounting": ("Devices Accounting", "Учет приборов"), "Add Device": ("+ Add Device", "+ Добавить прибор"),
            "Add device": ("Add device", "Добавить прибор"), "Edit Device": ("Edit Device", "Редактировать Прибор"),
            "No Devices Available": ("No Devices Available", "Нет доступных приборов"), "Finance Accounting": ("Finance Accounting", "Финансовый учет"),
            "Home appliances": ("Home appliances", "Домашняя техника"), "Add Tech": ("+ Add tech", "+ Добавить технику"),
            "There is no added technology yet": ("There is no added technology yet", "Пока нет добавленной техники"),
            "Recommendations": ("Recommendations", "Рекомендации"), "Settings": ("Settings", "Настройки"),
            "Get Started": ("Get Started", "Начать"), "Month": ("Month", "Месяц"), "Year": ("Year", "Год"), "AllTime": ("All time", "Всё время"),
            "All time": ("All time", "Все время"), "Expenses": ("Expenses", "Расходы"),
            "Electricity": ("Electricity", "электричество"), "Gas": ("Gas", "газ"), "HotWater": ("Hot water", "горячая вода"), "ColdWater": ("Cold water", "холодная вода"),
            "EnterDeviceName": ("Enter device name", "Введите название прибора"), "SelectDeviceType": ("Select device type", "Выберите тип прибора"),
            "Indication": ("Indication", "Показания"), "UnitCost": ("Unit cost", "Стоимость единицы"), "Inspection": ("Inspection", "Проверка"),
            "Reminder": ("Reminder", "Напоминание"), "LeaveComment": ("Leave a comment", "оставьте комментарий"), "Photo": ("Photo", "Фото"),
            "AddPhoto": ("Add photo", "Добавить фото"), "Cancel": ("Cancel", "Отменить"), "Save": ("Save", "Сохранить"), "Delete": ("Delete", "Удалить"),
            "Add tech": ("Add tech", "Добавить технику"), "Edit tech": ("Edit tech", "Редактировать технику"), "TechNamePlaceholder": ("Enter tech name", "Название техники"),
            "SelectTechType": ("Select type of tech", "Выберите вид техники"), "AddRepairDate": ("Add repair date", "Добавить дату ремонтных работ"),
            "RepairsHistory": ("Repair history", "История ремонтных работ"), "Privacy Policy": ("Privacy Policy", "Политика конфиденциальности"),
            "Language": ("Language", "Язык"), "Currency": ("Currency", "Валюта"), "RepairDateLabel": ("Repair date", "Дата ремонта"),
            "CostLabel": ("Cost", "Стоимость"), "DescribeRepairPlaceholder": ("Describe the repair work", "Опишите проведенные работы"),
            "RUB": ("rub", "руб"), "USD": ("usd", "дол"), "EUR": ("euro", "евро")
        ]
        guard let value = values[key] else { return key }
        return language == .ru ? value.1 : value.0
    }

    var locale: Locale { Locale(identifier: language == .ru ? "ru_RU" : "en_US") }
    var currencyName: String { text(currency.rawValue) }
}

struct Reading: Codable, Identifiable, Hashable { var id = UUID(); var value: Double; var date: Date }
struct Inspection: Codable, Identifiable, Hashable { var id = UUID(); var date: Date; var notify: Bool; var comment: String }
struct Device: Codable, Identifiable, Hashable {
    var id = UUID(); var name: String; var type: Int; var unitCost: Double; var photos: [Data]; var reading: Reading; var inspection: Inspection
}
struct Repair: Codable, Identifiable, Hashable { var id = UUID(); var date: Date; var cost: Double; var comment: String }
struct Tech: Codable, Identifiable, Hashable { var id = UUID(); var name: String; var type: Int; var repairs: [Repair] }

final class AppStore: ObservableObject {
    @Published var devices: [Device] { didSet { save() } }
    @Published var tech: [Tech] { didSet { save() } }
    private let devicesKey = "swift.devices"
    private let techKey = "swift.tech"

    init() {
        let decoder = JSONDecoder()
        devices = UserDefaults.standard.data(forKey: devicesKey).flatMap { try? decoder.decode([Device].self, from: $0) } ?? []
        tech = UserDefaults.standard.data(forKey: techKey).flatMap { try? decoder.decode([Tech].self, from: $0) } ?? []
    }
    private func save() {
        let encoder = JSONEncoder()
        UserDefaults.standard.set(try? encoder.encode(devices), forKey: devicesKey)
        UserDefaults.standard.set(try? encoder.encode(tech), forKey: techKey)
    }
    func schedule(_ device: Device) {
        guard device.inspection.notify else { return }
        let content = UNMutableNotificationContent(); content.title = "Скоро проверка \(device.name)"; content.body = device.inspection.comment; content.sound = .default
        let parts = Calendar.current.dateComponents([.year,.month,.day,.hour,.minute], from: device.inspection.date)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "inspection-\(device.inspection.id)", content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)))
    }
}

enum Theme {
    static let blue = Color(red: 31/255, green: 164/255, blue: 224/255)
    static let pale = Color(red: 184/255, green: 227/255, blue: 248/255)
    static let ink = Color(red: 44/255, green: 44/255, blue: 44/255)
    static let border = Color(red: 139/255, green: 207/255, blue: 238/255)
    static let green = Color(red: 61/255, green: 185/255, blue: 160/255)
    static let red = Color(red: 239/255, green: 98/255, blue: 94/255)
    static let orange = Color(red: 238/255, green: 158/255, blue: 78/255)
}

extension Font {
    static func jost(_ size: CGFloat, medium: Bool = false) -> Font { .custom(medium ? "Jost-Medium" : "Jost-Regular", size: size) }
}

