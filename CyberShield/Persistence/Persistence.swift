import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        for i in 0..<10 {
            let newScan = ScanHistory(context: viewContext)
            newScan.id = UUID()
            newScan.timestamp = Date()
            newScan.type = "URL"
            newScan.content = "https://suspicious-link.com/login"
            newScan.result = "Suspicious"
            newScan.riskScore = 75.0
            newScan.details = "Suspicious domain detected; Not using HTTPS"
        }
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        
        let entity = NSEntityDescription()
        entity.name = "ScanHistory"
        entity.managedObjectClassName = "ScanHistory"
        
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = true
        
        let typeAttr = NSAttributeDescription()
        typeAttr.name = "type"
        typeAttr.attributeType = .stringAttributeType
        typeAttr.isOptional = true
        
        let contentAttr = NSAttributeDescription()
        contentAttr.name = "content"
        contentAttr.attributeType = .stringAttributeType
        contentAttr.isOptional = true
        
        let resultAttr = NSAttributeDescription()
        resultAttr.name = "result"
        resultAttr.attributeType = .stringAttributeType
        resultAttr.isOptional = true
        
        let timestampAttr = NSAttributeDescription()
        timestampAttr.name = "timestamp"
        timestampAttr.attributeType = .dateAttributeType
        timestampAttr.isOptional = true
        
        let detailsAttr = NSAttributeDescription()
        detailsAttr.name = "details"
        detailsAttr.attributeType = .stringAttributeType
        detailsAttr.isOptional = true
        
        let riskScoreAttr = NSAttributeDescription()
        riskScoreAttr.name = "riskScore"
        riskScoreAttr.attributeType = .doubleAttributeType
        riskScoreAttr.defaultValue = 0.0
        
        entity.properties = [idAttr, typeAttr, contentAttr, resultAttr, timestampAttr, detailsAttr, riskScoreAttr]
        model.entities = [entity]
        
        return model
    }

    init(inMemory: Bool = false) {
        let model = PersistenceController.createModel()
        container = NSPersistentContainer(name: "CyberShield", managedObjectModel: model)
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
