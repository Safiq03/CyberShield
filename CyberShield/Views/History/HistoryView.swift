import SwiftUI
import CoreData

struct HistoryView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ScanHistory.timestamp, ascending: false)],
        animation: .default)
    private var scans: FetchedResults<ScanHistory>
    
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    @State private var pdfData: Data?
    @State private var showingShareSheet = false
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text("Scan History")
                        .font(.headline)
                    Spacer()
                    Button(action: { exportReport() }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.blue)
                            .padding(.trailing, 10)
                    }
                    Button(action: { clearHistory() }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
                .padding()
                
                if scans.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "clock.badge.exclamationmark")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No scan history found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(scans) { scan in
                            ScanHistoryRow(scan: scan)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        }
                        .onDelete(perform: deleteScans)
                    }
                    .listStyle(.plain)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingShareSheet) {
            if let data = pdfData {
                ShareSheet(activityItems: [data])
            }
        }
    }
    
    private func exportReport() {
        let scansArray = scans.map { $0 }
        if let data = PDFExportService.shared.generateReport(scans: scansArray) {
            self.pdfData = data
            self.showingShareSheet = true
        }
    }
    
    private func deleteScans(offsets: IndexSet) {
        withAnimation {
            offsets.map { scans[$0] }.forEach(viewContext.delete)
            do {
                try viewContext.save()
            } catch {
                print("Error deleting scan: \(error)")
            }
        }
    }
    
    private func clearHistory() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = ScanHistory.fetchRequest()
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try viewContext.execute(batchDeleteRequest)
            try viewContext.save()
        } catch {
            print("Error clearing history: \(error)")
        }
    }
}

struct ScanHistoryRow: View {
    let scan: ScanHistory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(color)
                    .padding(8)
                    .background(color.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(scan.type ?? "Scan")
                        .font(.subheadline)
                        .fontWeight(.bold)
                    Text(scan.timestamp ?? Date(), style: .date)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text(scan.result ?? "Unknown")
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.1))
                    .foregroundColor(color)
                    .cornerRadius(6)
            }
            
            Text(scan.content ?? "")
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            if let details = scan.details, !details.isEmpty {
                Divider()
                Text(details)
                    .font(.caption2)
                    .foregroundColor(.primary.opacity(0.8))
            }
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
    
    var color: Color {
        switch scan.result {
        case "Safe": return .green
        case "Suspicious": return .orange
        case "Dangerous": return .red
        default: return .gray
        }
    }
    
    var iconName: String {
        switch scan.type {
        case "URL": return "link"
        case "Password": return "key.fill"
        case "SMS": return "message.fill"
        case "Screenshot": return "camera.viewfinder"
        default: return "shield"
        }
    }
}
