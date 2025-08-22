module MyModule::MedicalRecord {
    use std::signer;
    use std::string::String;
    
    /// Struct representing a medical record with encrypted data
    struct MedicalRecord has store, key {
        patient_id: u64,           // Unique identifier for the patient
        encrypted_data: String,    // Encrypted medical data
        doctor_address: address,   // Address of the authorized doctor
        timestamp: u64,            // Record creation timestamp
        is_active: bool,           // Whether the record is active
    }
    
    /// Error codes
    const E_RECORD_NOT_FOUND: u64 = 1;
    const E_UNAUTHORIZED_ACCESS: u64 = 2;
    const E_RECORD_INACTIVE: u64 = 3;
    
    /// Function to store a new medical record (only callable by authorized doctors)
    public fun store_record(
        doctor: &signer, 
        patient_id: u64, 
        encrypted_data: String, 
        timestamp: u64
    ) {
        let doctor_addr = signer::address_of(doctor);
        
        let record = MedicalRecord {
            patient_id,
            encrypted_data,
            doctor_address: doctor_addr,
            timestamp,
            is_active: true,
        };
        
        move_to(doctor, record);
    }
    
    /// Function to retrieve medical record (only accessible by the authorized doctor)
    public fun retrieve_record(
        doctor: &signer, 
        record_owner: address
    ): (u64, String, u64) acquires MedicalRecord {
        let doctor_addr = signer::address_of(doctor);
        
        assert!(exists<MedicalRecord>(record_owner), E_RECORD_NOT_FOUND);
        
        let record = borrow_global<MedicalRecord>(record_owner);
        
        // Verify that only the authorized doctor can access the record
        assert!(record.doctor_address == doctor_addr, E_UNAUTHORIZED_ACCESS);
        assert!(record.is_active, E_RECORD_INACTIVE);
        
        (record.patient_id, record.encrypted_data, record.timestamp)
    }
}