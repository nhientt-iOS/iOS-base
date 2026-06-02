import Dependencies
import OSLog
import SQLiteData

private let logger = Logger(subsystem: "AppDatabase", category: "Database")

public func appDatabase() throws -> any DatabaseWriter {
    let database = try SQLiteData.defaultDatabase()
    logger.debug("App database: open \"\(database.path)\"")

    var migrator = DatabaseMigrator()

    #if DEBUG
        migrator.eraseDatabaseOnSchemaChange = true
    #endif

    // Register migrations here as the app grows. Example:
    //
    // migrator.registerMigration("Create users table") { db in
    //     try #sql("""
    //         CREATE TABLE "users" (
    //             "id" TEXT PRIMARY KEY NOT NULL ON CONFLICT REPLACE DEFAULT (uuid()),
    //             "name" TEXT NOT NULL ON CONFLICT REPLACE DEFAULT ''
    //         ) STRICT
    //     """).execute(db)
    // }

    try migrator.migrate(database)
    return database
}

extension DependencyValues {
    public mutating func bootstrapDatabase() throws {
        self.defaultDatabase = try appDatabase()
    }
}
