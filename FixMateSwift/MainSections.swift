import SwiftUI
import WebKit

struct FinanceView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: AppStore
    @State private var period = 0
    private var start: Date? { period == 0 ? Calendar.current.date(byAdding: .day, value: -30, to: Date()) : period == 1 ? Calendar.current.date(byAdding: .day, value: -365, to: Date()) : nil }
    private var costs: [Double] { (0..<4).map { type in store.devices.filter {$0.type == type && (start == nil || $0.reading.date >= start!)}.reduce(0) {$0 + $1.unitCost * $1.reading.value} } }
    var body: some View {
        ZStack { GradientBackground(); ScrollView {
            VStack(spacing: 16) {
                HStack(spacing: 0) { ForEach(0..<3) { i in Button { period = i } label: { Text(settings.text(["Month","Year","AllTime"][i])).font(.jost(16)).foregroundStyle(i == period ? Theme.blue : .white).frame(width:110,height:40).background(i == period ? Color(red:237/255,green:248/255,blue:253/255) : Theme.blue) }.buttonStyle(.plain) } }.padding(10).background(.white).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.blue)).clipShape(RoundedRectangle(cornerRadius:8))
                Text(rangeText).font(.jost(20, medium:true)).foregroundStyle(Theme.ink)
                PieChart(values: costs).frame(width:236,height:236).overlay(VStack(spacing:2){ Text(settings.text("Expenses")).font(.jost(16)); Text("\(Int(costs.reduce(0,+))) \(settings.currencyName)").font(.jost(18,medium:true)) })
                LazyVGrid(columns:[GridItem(.fixed(170)),GridItem(.fixed(170))],spacing:10) { ForEach(0..<4) { i in category(i) } }
            }.padding(.top,10).padding(.bottom,30)
        } }
    }
    private var rangeText: String { guard let start else { return settings.text("All time") }; let f = DateFormatter(); f.dateFormat="dd.MM.yyyy"; return "\(f.string(from:start)) – \(f.string(from:Date()))" }
    private func category(_ i:Int) -> some View { let names=["Electricity","Gas","ColdWater","HotWater"]; let icons=["electricity","gas","cold water","hot water"]; let colors=[Theme.green,Theme.red,Theme.blue,Theme.border]; return VStack(spacing:2){ HStack(spacing:8){Image(icons[i]).resizable().scaledToFit().frame(width:24,height:24);Text(settings.text(names[i])).font(.jost(16,medium:true)).foregroundStyle(colors[i])};Text("\(Int(costs[i])) \(settings.currencyName)").font(.jost(16)).foregroundStyle(Theme.ink) }.frame(width:170,height:72).background(.white).overlay(RoundedRectangle(cornerRadius:12).stroke(colors[i])) }
}

struct PieChart: View {
    let values:[Double]
    private let colors=[Theme.green,Theme.red,Theme.blue,Theme.border]
    var body: some View { let total=max(values.reduce(0,+),1); ZStack { if values.reduce(0,+)==0 { Circle().stroke(Color.gray.opacity(0.22),lineWidth:34) } else { ForEach(0..<values.count,id:\.self){ i in Circle().trim(from:values.prefix(i).reduce(0,+)/total,to:values.prefix(i+1).reduce(0,+)/total).stroke(colors[i],style:StrokeStyle(lineWidth:34,lineCap:.butt)).rotationEffect(.degrees(-90)) } } } }
}

struct TechView: View {
    @EnvironmentObject private var settings:AppSettings; @EnvironmentObject private var store:AppStore
    @State private var add=false; @State private var editing:Tech?
    var body:some View { ZStack { GradientBackground(); VStack(spacing:12){ PrimaryButton(title:settings.text("Add Tech")){add=true}.frame(width:350); if store.tech.isEmpty {Spacer();Text(settings.text("There is no added technology yet")).font(.jost(12)).foregroundStyle(.gray);Spacer()} else { ScrollView { LazyVGrid(columns:[GridItem(.fixed(170)),GridItem(.fixed(170))],spacing:9){ForEach(store.tech){item in Button{editing=item}label:{ZStack(alignment:.topLeading){Image(frames[item.type]).resizable().frame(width:170,height:100);Text(item.name).font(.jost(16)).foregroundStyle(Theme.ink).lineLimit(1).padding(8)}.clipShape(RoundedRectangle(cornerRadius:8))}.buttonStyle(.plain)}}}}}.padding(.top,8) }.fullScreenCover(isPresented:$add){TechForm(tech:nil)}.fullScreenCover(item:$editing){TechForm(tech:$0)} }
    private let frames=["socket frame","TV frame","fridge frame","washing machine frame","sound frame","microwave frame","kitchen stove frame","device frame","printer frame","computer frame","connection frame","mixer frame","dishwasher frame","camera frame"]
}

struct TechForm:View {
    @Environment(\.dismiss) private var dismiss; @EnvironmentObject private var settings:AppSettings; @EnvironmentObject private var store:AppStore
    let original:Tech?; @State private var name:String; @State private var type:Int; @State private var repairs:[Repair]; @State private var showRepair=false; @State private var editingRepair:Repair?
    private let icons=["socket","tv","fridge","washing machine","sound","microwave","plate","device","printer","computer","connection","mixer","dishwasher","camera"]
    init(tech:Tech?){original=tech;_name=State(initialValue:tech?.name ?? "");_type=State(initialValue:tech?.type ?? 0);_repairs=State(initialValue:tech?.repairs ?? [])}
    var body:some View { VStack(spacing:0){FormHeader(title:settings.text(original == nil ? "Add tech":"Edit tech"),close:{dismiss()});ZStack{GradientBackground();VStack(alignment:.leading,spacing:16){FramedField(placeholder:settings.text("TechNamePlaceholder"),text:$name);Text(settings.text("SelectTechType")).font(.jost(16));LazyVGrid(columns:Array(repeating:GridItem(.flexible()),count:7),spacing:12){ForEach(0..<14){i in Button{type=i}label:{Image(i==type ? "\(icons[i]) pressed":icons[i]).resizable().scaledToFit().frame(width:24,height:24)}.buttonStyle(.plain)}};FormButton(title:settings.text("AddRepairDate")){showRepair=true};Text(settings.text("RepairsHistory")).font(.jost(16));ScrollView{VStack(spacing:4){ForEach(repairs){r in Button{editingRepair=r}label:{HStack{Image("calendar").resizable().frame(width:24,height:24);Text(r.date.formatted(date:.numeric,time:.omitted));Image("coins").resizable().frame(width:24,height:24);Text(String(format:"%.2f %@",r.cost,settings.currencyName));Spacer();Image("edit")}.font(.jost(14)).foregroundStyle(Theme.ink).padding(8).frame(height:36).background(.white).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.blue))}.buttonStyle(.plain)}}};HStack(spacing:10){FormButton(title:settings.text(original == nil ? "Cancel":"Delete")){if let original{store.tech.removeAll{$0.id==original.id}};dismiss()};FormButton(title:settings.text("Save")){save()}}}.frame(width:350).padding(.vertical,16)}}.sheet(isPresented:$showRepair){RepairForm(repair:nil){repairs.append($0)}}.sheet(item:$editingRepair){repair in RepairForm(repair:repair){updated in if let i=repairs.firstIndex(where:{$0.id==updated.id}){repairs[i]=updated}} onDelete:{repairs.removeAll{$0.id==repair.id}}} }
    private func save(){guard !name.isEmpty else{return};let item=Tech(id:original?.id ?? UUID(),name:name,type:type,repairs:repairs);if let i=store.tech.firstIndex(where:{$0.id==item.id}){store.tech[i]=item}else{store.tech.append(item)};dismiss()}
}

struct RepairForm:View {
    @Environment(\.dismiss) private var dismiss; @EnvironmentObject private var settings:AppSettings; let original:Repair?; let onSave:(Repair)->Void; var onDelete:(()->Void)?=nil
    @State private var date:Date;@State private var cost:String;@State private var comment:String
    init(repair:Repair?,onSave:@escaping(Repair)->Void,onDelete:(()->Void)?=nil){original=repair;self.onSave=onSave;self.onDelete=onDelete;_date=State(initialValue:repair?.date ?? Date());_cost=State(initialValue:repair.map{String(format:"%.2f",$0.cost)} ?? "");_comment=State(initialValue:repair?.comment ?? "")}
    var body:some View{ZStack{Color.black.opacity(0.3).ignoresSafeArea();VStack(alignment:.leading,spacing:10){HStack{Text(settings.text(original == nil ? "AddRepairDate":"Edit repair")).font(.jost(20,medium:true));Spacer();Button{dismiss()}label:{Image("cross")}};HStack{VStack(alignment:.leading){Text(settings.text("RepairDateLabel")).font(.jost(14));DatePicker("",selection:$date,displayedComponents:.date).labelsHidden().frame(width:160,height:38).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.border))};VStack(alignment:.leading){Text(settings.text("CostLabel")).font(.jost(14));FramedField(placeholder:"000.00",text:$cost,icon:"coins",keyboard:.decimalPad).frame(width:170,height:38)}};TextEditor(text:$comment).font(.jost(15)).frame(height:68).overlay(RoundedRectangle(cornerRadius:8).stroke(Theme.border));HStack(spacing:10){FormButton(title:settings.text(original == nil ? "Cancel":"Delete")){if original != nil{onDelete?()};dismiss()};FormButton(title:settings.text("Save")){onSave(Repair(id:original?.id ?? UUID(),date:date,cost:Double(cost.replacingOccurrences(of:",",with:".")) ?? 0,comment:comment));dismiss()}}}.padding(15).frame(width:390,height:298).background(.white).clipShape(RoundedRectangle(cornerRadius:15))}}
}

struct ArticlesView:View { @EnvironmentObject private var settings:AppSettings; var body:some View{ZStack{GradientBackground();ScrollView(showsIndicators:false){Image("article_\(settings.language.rawValue)").resizable().scaledToFit().frame(width:355).padding(.top,16)}}} }

struct SettingsView:View {
    @EnvironmentObject private var settings:AppSettings;@State private var policy=false
    var body:some View{ZStack{GradientBackground();VStack(spacing:20){ZStack{Image("language_\(settings.language.rawValue)").resizable().frame(width:350,height:50);HStack(spacing:0){Spacer();Button{settings.language = .ru}label:{Image(settings.language == .ru ? "Ru select":"Ru")}.frame(width:50,height:30);Button{settings.language = .en}label:{Image(settings.language == .en ? "En select":"En")}.frame(width:50,height:30)}.padding(.trailing,20)};ZStack{Image("currency_\(settings.language.rawValue)").resizable().frame(width:350,height:50);HStack(spacing:0){Spacer();currency(.RUB,"Rub","Rub_sel");currency(.USD,"Dollar","Dollar_sel");currency(.EUR,"Euro","Euro_sel")}.padding(.trailing,20)};Button{policy=true}label:{Image("policy_\(settings.language.rawValue)").resizable().frame(width:350,height:50)}.buttonStyle(.plain);Spacer()}.padding(.top,32)}.fullScreenCover(isPresented:$policy){PolicyView()} }
    private func currency(_ value:Currency,_ normal:String,_ selected:String)->some View{Button{settings.currency=value}label:{Image(settings.currency==value ? selected:normal)}.frame(width:50,height:30).buttonStyle(.plain)}
}

struct PolicyView:View {@Environment(\.dismiss)private var dismiss;@EnvironmentObject private var settings:AppSettings;var body:some View{VStack(spacing:0){FormHeader(title:settings.text("Privacy Policy"),close:{dismiss()});WebView()}}}
struct WebView:UIViewRepresentable{func makeUIView(context:Context)->WKWebView{let view=WKWebView();if let url=Bundle.main.url(forResource:"terms",withExtension:"html"){view.loadFileURL(url,allowingReadAccessTo:url.deletingLastPathComponent())};return view};func updateUIView(_ uiView:WKWebView,context:Context){}}
