
import Foundation

enum SupabaseConfig {
    static var projectURL: URL = URL(string: "https://TU-PROJECT.supabase.co")!
    static var anonKey: String = "TU-ANON-KEY"
}

// MARK: - Models (simples)
struct CheckInPayload: Codable {
    let user_id: String
    let mood: Int
    let craving: Int
    let sleep_hours: Int?
    let triggers: [String]?
    let notes: String?
}

struct AppointmentPayload: Codable {
    let patient_id: String
    let reason: String
    let modality: String  // 'presencial' | 'virtual'
    let urgency: String   // 'alta' | 'media' | 'baja'
    let preferred_datetimes: [String]? // ISO8601
}

// MARK: - Networking
final class SupabaseClient {
    private func makeRequest(path: String, method: String = "GET") -> URLRequest {
        var req = URLRequest(url: SupabaseConfig.projectURL.appending(path: "/rest/v1/" + path))
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(SupabaseConfig.anonKey, forHTTPHeaderField: "apikey")
        req.setValue("Bearer " + SupabaseConfig.anonKey, forHTTPHeaderField: "Authorization")
        return req
    }

    func postCheckIn(_ payload: CheckInPayload) async throws {
        var req = makeRequest(path: "checkins", method: "POST")
        req.setValue("return=representation", forHTTPHeaderField: "Prefer")
        req.httpBody = try JSONEncoder().encode(payload)
        let (_, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NSError(domain: "Supabase", code: 1, userInfo: [NSLocalizedDescriptionKey:"No se pudo crear el check-in"])
        }
    }

    func requestAppointment(_ payload: AppointmentPayload) async throws {
        var req = makeRequest(path: "appointments", method: "POST")
        req.setValue("return=representation", forHTTPHeaderField: "Prefer")
        req.httpBody = try JSONEncoder().encode(payload)
        let (_, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NSError(domain: "Supabase", code: 2, userInfo: [NSLocalizedDescriptionKey:"No se pudo crear la cita"])
        }
    }
}
