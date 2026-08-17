import SwiftUI
import PhotosUI

struct DevicesView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: AppStore
    @State private var editing: Device?
    @State private var showAdd = false

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 12) {
                PrimaryButton(title: settings.text("Add Device")) { showAdd = true }.frame(width: 350)
                if store.devices.isEmpty {
                    Spacer(); Text(settings.text("No Devices Available")).font(.jost(16)).foregroundStyle(.gray); Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.fixed(170)), GridItem(.fixed(170))], spacing: 9) {
                            ForEach(store.devices) { device in
                                Button { editing = device } label: {
                                    ZStack(alignment: .topLeading) {
                                        Image(deviceColor(device.type)).resizable().frame(width: 170, height: 100)
                                        Text(device.name).lineLimit(1).font(.jost(16)).foregroundStyle(Theme.ink).padding(8)
                                    }.clipShape(RoundedRectangle(cornerRadius: 8))
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
            }.padding(.top, 8)
        }
        .fullScreenCover(isPresented: $showAdd) { DeviceForm(device: nil) }
        .fullScreenCover(item: $editing) { DeviceForm(device: $0) }
    }
    private func deviceColor(_ type: Int) -> String { ["green", "red", "orange", "blue"][max(0, min(3, type))] }
}

struct DeviceForm: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: AppStore
    let original: Device?
    @State private var name: String
    @State private var type: Int
    @State private var indication: String
    @State private var indicationDate: Date
    @State private var unitCost: String
    @State private var inspectionDate: Date
    @State private var reminder: Bool
    @State private var comment: String
    @State private var photos: [Data]
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var error = false

    init(device: Device?) {
        original = device
        _name = State(initialValue: device?.name ?? "")
        _type = State(initialValue: device?.type ?? 0)
        _indication = State(initialValue: device.map { String(format: "%.2f", $0.reading.value) } ?? "")
        _indicationDate = State(initialValue: device?.reading.date ?? Date())
        _unitCost = State(initialValue: device.map { String(format: "%.2f", $0.unitCost) } ?? "")
        _inspectionDate = State(initialValue: device?.inspection.date ?? Date())
        _reminder = State(initialValue: device?.inspection.notify ?? false)
        _comment = State(initialValue: device?.inspection.comment ?? "")
        _photos = State(initialValue: device?.photos ?? [])
    }

    var body: some View {
        VStack(spacing: 0) {
            FormHeader(title: settings.text(original == nil ? "Add device" : "Edit Device"), close: { dismiss() })
            ZStack {
                GradientBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        FramedField(placeholder: settings.text("EnterDeviceName"), text: $name)
                        section(settings.text("SelectDeviceType"))
                        LazyVGrid(columns: [GridItem(.fixed(170)), GridItem(.fixed(170))], spacing: 10) {
                            ForEach(0..<4) { index in
                                Button { type = index } label: {
                                    HStack { Image(["electricity","gas","hot water","cold water"][index]).resizable().scaledToFit().frame(width: 24,height:24); Text([settings.text("Electricity"),settings.text("Gas"),settings.text("HotWater"),settings.text("ColdWater")][index]).font(.jost(16)).foregroundStyle(.black) }
                                        .frame(maxWidth: .infinity, minHeight: 40).background(type == index ? Color(red: 237/255, green: 248/255, blue: 253/255) : .white)
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(type == index ? Theme.blue : Theme.border, lineWidth: type == index ? 3 : 1))
                                }.buttonStyle(.plain)
                            }
                        }
                        section(settings.text("Indication"))
                        HStack(spacing: 10) {
                            FramedField(placeholder: settings.language == .ru ? "000,00" : "000.00", text: $indication, icon: "indications frame", keyboard: .decimalPad)
                            DateField(date: $indicationDate)
                        }
                        section(settings.text("UnitCost"))
                        FramedField(placeholder: settings.language == .ru ? "000,00" : "000.00", text: $unitCost, icon: "coins", keyboard: .decimalPad).frame(width: 170)
                        section(settings.text("Inspection"))
                        HStack(spacing: 10) {
                            DateField(date: $inspectionDate)
                            Button { reminder.toggle() } label: {
                                HStack { Text(settings.text("Reminder")).font(.jost(16)).foregroundStyle(reminder ? .black : .gray); Spacer(); Image(reminder ? "switch active" : "switch").resizable().scaledToFit().frame(width: 28,height:28) }
                                    .padding(.horizontal,10).frame(height:50).background(.white).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.border))
                            }.buttonStyle(.plain)
                        }
                        TextEditor(text: $comment).font(.jost(16)).frame(height: 50).padding(.horizontal, 6).background(.white).overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border)).overlay(alignment:.topLeading) { if comment.isEmpty { Text(settings.text("LeaveComment")).font(.jost(16)).foregroundStyle(.gray).padding(.top,9).padding(.leading,11).allowsHitTesting(false) } }
                        section(settings.text("Photo"))
                        PhotosPicker(selection: $selectedPhotos, matching: .images) {
                            HStack { Image("plus"); Image("add picture"); Text(settings.text("AddPhoto")).font(.jost(16)) }.foregroundStyle(.white).frame(maxWidth:.infinity,minHeight:40).background(Theme.blue).clipShape(RoundedRectangle(cornerRadius:8))
                        }.onChange(of: selectedPhotos) { items in Task { for item in items { if let data = try? await item.loadTransferable(type: Data.self) { photos.append(data) } } } }
                        if !photos.isEmpty { ScrollView(.horizontal) { HStack { ForEach(Array(photos.enumerated()), id:\.offset) { index, data in if let image = UIImage(data:data) { ZStack(alignment:.topTrailing) { Image(uiImage:image).resizable().scaledToFill().frame(width:100,height:100).clipped().clipShape(RoundedRectangle(cornerRadius:8)); Button { photos.remove(at:index) } label: { Image("delete").padding(4) } } } } } } }
                        HStack(spacing: 10) {
                            FormButton(title: settings.text(original == nil ? "Cancel" : "Delete")) { original == nil ? dismiss() : delete() }
                            FormButton(title: settings.text("Save")) { save() }
                        }.padding(.top, 10)
                    }.frame(width: 350).padding(.vertical, 12)
                }
            }
        }.alert(settings.text("Error"), isPresented: $error) { Button("OK") {} } message: { Text(settings.language == .ru ? "Пожалуйста, заполните все поля." : "Please fill all fields.") }
    }
    private func section(_ text: String) -> some View { Text(text).font(.jost(20)).foregroundStyle(.black).frame(height:30) }
    private func parsed(_ text: String) -> Double { Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    private func save() {
        guard !name.isEmpty, !indication.isEmpty, !unitCost.isEmpty else { error = true; return }
        let device = Device(id: original?.id ?? UUID(), name: name, type: type, unitCost: parsed(unitCost), photos: photos, reading: Reading(id: original?.reading.id ?? UUID(), value: parsed(indication), date: indicationDate), inspection: Inspection(id: original?.inspection.id ?? UUID(), date: inspectionDate, notify: reminder, comment: comment))
        if let index = store.devices.firstIndex(where: {$0.id == device.id}) { store.devices[index] = device } else { store.devices.append(device) }
        store.schedule(device); dismiss()
    }
    private func delete() { if let original { store.devices.removeAll { $0.id == original.id } }; dismiss() }
}

struct FormHeader: View {
    let title: String; let close: () -> Void
    var body: some View { ZStack { Text(title).font(.jost(24)); HStack { Button(action: close) { Image("back").resizable().scaledToFit().frame(width:30,height:30) }.buttonStyle(.plain); Spacer() } }.padding(.horizontal,20).frame(height:54).background(.white) }
}

struct DateField: View {
    @EnvironmentObject private var settings: AppSettings
    @Binding var date: Date
    var body: some View {
        ZStack { HStack { Image("calendar").resizable().scaledToFit().frame(width:24,height:24); Text(date.formatted(.dateTime.day().month(.abbreviated).year().locale(settings.locale))).font(.jost(14)); Spacer() }.padding(.horizontal,10).frame(height:50).background(.white).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.border)); DatePicker("", selection:$date, displayedComponents:.date).labelsHidden().opacity(0.015) }
    }
}
