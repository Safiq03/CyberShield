import Foundation
import CoreData

@objc(ScanHistory)
public class ScanHistory: NSManagedObject {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ScanHistory> {
        return NSFetchRequest<ScanHistory>(entityName: "ScanHistory")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var type: String?
    @NSManaged public var content: String?
    @NSManaged public var result: String?
    @NSManaged public var timestamp: Date?
    @NSManaged public var details: String?
    @NSManaged public var riskScore: Double
}

extension ScanHistory: Identifiable {}
