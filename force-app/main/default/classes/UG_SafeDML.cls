/*--------------------------------------------------------------------------------------------------------------------+
Developed and maintained by: Eric Clay (eric@ultrageek.com) -- https://github.com/escgeek/SafeDML.git
-----------------------------------------------------------------------------------------------------------------------
Versions:
2019-05-19 - First Iteration
2022-09-22 - Updates for publishing to GitHub
2023-07-12 - Quality of Life updates: Shorter safeDML method, Upsert field support
2023-08-07 - Converted class to Singleton design pattern
-----------------------------------------------------------------------------------------------------------------------
Test Class: UG_UtilityClassTest
--------------------------------------------------------------------------------------------------------------------+*/
public without sharing class UG_SafeDML {
    // Recursive Controls - Used to control resursiveness by checking this value - Code example: if(UG_SafeDML.updatesPending){ return; }
    public static Boolean updatesPending = false;
    public static Boolean errors = false;
    public static List<String> errorMessages;
    // safeDML attributes
    private String sourceName; // The source of the error which for apex should be class.method notation such as 'accountTriggerHandler.accountShares'
    private String sourceObject; // The object of the source records
    private String upsertField; // Upsert field
    private String errorMessage; // Custom error message otherwise the the default is 'Inserting Account records' where 'Insert' is the DML action and 'Account is the Object'
    private Boolean cpqTriggers = false; // safeDML turns off and on the CPQ triggers while the DML happens
    private Boolean hasDmlErrors = false; // Set true when there are DML errors - efficient way for determining if there were DML errors without having to look at the related result records
    private Integer resursiveDmlLoop = 0; // Tracks if the system is preventing the system from creating records which would cause a loop
    private Boolean returnDatabaseResults = false; // safeDML returns the results when set to true otherwise returns null
    private List<UG_SafeDML.DatabaseResult> databaseResults; // Database Results
    // Required first step - Set the Source
    public static UG_SafeDML source(String sourceName){
        // Instantiate Class
        UG_SafeDML safeSettings = new UG_SafeDML();
        updatesPending = true; // Prevents triggers that have the 'UG_SafeDML.updatesPending' check from refiring
        safeSettings.sourceName = sourceName;
        return safeSettings;
    }
    /**************
    *   Options   *
    **************/
    // Set custom error message - Optional
    public UG_SafeDML errorMessage(String errorMessage){
        this.errorMessage = errorMessage;
        return this;
    }
    // Return the databaseResults within the return - Optional
    public UG_SafeDML returnResults(){
        this.returnDatabaseResults = true;
        return this;
    }
    // Set Source Object - Optional
    public UG_SafeDML sourceObject(String sourceObject){
        this.sourceObject = sourceObject;
        return this;
    }
    // Set the upsert field - Optional
    public UG_SafeDML upsertField(String upsertField){
        this.upsertField = upsertField;
        return this;
    }
    //  Disable/enable CPQ triggers during DML - Optional
    public UG_SafeDML disableCPQTriggers(){
        this.cpqTriggers = true;
        toggleCPQTriggers(true);
        return this;
    }
    /******************
    *   DML Actions   *
    ******************/
    // Insert
    public UG_SafeDML insertRecords(SObject record){
        return insertRecords(new List<SObject>{record});
    }
    public UG_SafeDML insertRecords(List<SObject> records){
        List<Database.SaveResult> results = Database.insert(records, false);
        return catchErrors('Insert', records, JSON.serialize(results));
    }
    // Update
    public UG_SafeDML updateRecords(SObject record){
        return updateRecords(new List<SObject>{record});
    }
    public UG_SafeDML updateRecords(List<SObject> records){
        List<Database.SaveResult> results = Database.update(records, false);
        return catchErrors('Update', records, JSON.serialize(results));
    }
    // Upsert Requests
    public UG_SafeDML upsertRecords(SObject record){
        return upsertRecords(new List<SObject>{record});
    }
    public UG_SafeDML upsertRecords(List<SObject> records){
        List<Database.UpsertResult> results;
        if(this.upsertField != null && records.size() > 0){
            sourceObject(records); // Set the Source Object
            Schema.SObjectField externalField = Schema.getGlobalDescribe().get(this.sourceObject).getDescribe().fields.getMap().get(this.upsertField);
            results = Database.upsert(records, externalField, false);
        }
        else{
            results = Database.upsert(records, false);
        }
        return catchErrors('Upsert', records, JSON.serialize(results));
    }
    // Delete Requests
    public UG_SafeDML deleteRecords(SObject record){
        return deleteRecords(new List<SObject>{record});
    }
    public UG_SafeDML deleteRecords(List<SObject> records){
        List<Database.DeleteResult> results = Database.delete(records, false);
        return catchErrors('Delete', records, JSON.serialize(results));
    }
    // Undelete Requests
    public UG_SafeDML undeleteRecords(SObject record){
        return undeleteRecords(new List<SObject>{record});
    }
    public UG_SafeDML undeleteRecords(List<SObject> records){
        List<Database.UndeleteResult> results = Database.undelete(records, false);
        return catchErrors('Undelete', records, JSON.serialize(results));
    }
    /****************************
    *   Error handling method   *
    ****************************/
    public UG_SafeDML catchErrors(String dmlType, List<SObject> records, String jsonResults){
        afterDML(); // Resets the resursive trigger variable and turns CPQ triggers back on if applicable
        system.debug('[DML ' + dmlType + ' Action][' + this?.sourceName + '][' + records.size() + '] - ' + records);
        if(records.size() > 0){
            // Returned Errors
            errorMessages = (errorMessages == null) ? new List<String>() : errorMessages;
            // Set the Source Object
            sourceObject(records);
            Integer index = 0;
            List<SafeDML_Errors__c> errorsList = new List<SafeDML_Errors__c>();
            list<UG_SafeDML.DatabaseResult> results = (list<UG_SafeDML.DatabaseResult>) JSON.deserialize(jsonResults, list<UG_SafeDML.DatabaseResult>.class);
            // Set the Error Message
            String errorMessage = (this?.errorMessage == null) ? checkType(dmlType) + 'ing ' + this.sourceObject + ' records' : this.errorMessage;
            // Set method name - Would recommend the class.method notation. Example: 'CPQ_UtilityClass.catchErrors'
            String sourceName = (this?.sourceName != null) ? this.sourceName : 'Class and method Not Provided';
            // We convert this as the results can be different
            for(DatabaseResult dml : results){
                if(!dml.success && !(this.resursiveDmlLoop > 1)){ // If resursiveDmlLoop is greater than 1 then the method is looping - edge case being the sandbox instance has run out of disk space
                    // Grab the record Id if it exists
                    String recordId = records.get(index).Id;
                    // Set the Error record - Will always be the first record
                    Error e = dml.errors[0];
                    System.debug('Error Thrown [' + this.sourceObject + '] Method [' + sourceName + '] Error [' + e + ']'); // This debug message helps when debugging test classes where an error record will not be persisted after the test class finishes
                    // The object and destination fields can be changed as needed to work with existing objects
                    errorsList.add(new SafeDML_Errors__c(
                        Object__c = this.sourceObject,
                        Source__c = sourceName,
                        Action__c = dmlType,
                        Error_Description__c = errorMessage,
                        Record_Id__c = recordId,
                        // Error Messages
                        Error_Message__c = e.message?.left(255),
                        Cause__c = e.statusCode,
                        Raw_Error_Message__c = String.valueOf(dml)?.left(255)
                    ));
                    errorMessages.add(e.message); // DML Error Support
                }
                ++index;
            }
            if(errorsList.size() > 0){
                this.hasDmlErrors = true;
                ++this.resursiveDmlLoop;
                insertRecords(errorsList);
            }
            if(this.returnDatabaseResults){
                this.databaseResults = results;
            }
        }
        return this;
    }
    //
    public void afterDML(){
        updatesPending = false; // Prevents triggers that have the 'UG_SafeDML.updatesPending' check from refiring
        toggleCPQTriggers(this.cpqTriggers);
    }
    /**********************
    *   Utility Classes   *
    **********************/
    // Toggles the CPQ triggers
    public void toggleCPQTriggers(Boolean disableCPQTriggers){
        // Toggle CPQ Triggers for updates that do not require CPQ automation
        // Note! - Uncomment this out if CPQ is installed
        /* if(disableCPQTriggers){
            if(SBQQ.TriggerControl.isEnabled()){
                SBQQ.TriggerControl.disable();
            } else {
                SBQQ.TriggerControl.enable();
            }
        } */
    }
    // Removes the trailing e for Update, Delete, Undelete, and Merge
    public static String checkType(String dmlType){
        return (dmlType.endsWith('e')) ? dmlType.substring(0, dmlType.length() - 1) : dmlType;
    }
    // Define the source object for error records - Optional
    public void sourceObject(List<SObject> records){
        this.sourceObject = (this.sourceObject == null && records != null && records.size() > 0) ? records[0].getSObjectType().getDescribe().getName() : this.sourceObject;
    }
    // DatabaseResult Object used to store results from database DML actions - by using inner class we can use 1 class to catch errors instead of multiple as the different types of DML return different result lists
    public class DatabaseResult {
        public Id id;
        public Boolean success;
        public List<Error> errors;
    }
    public class Error {
        public String statusCode;
        public String message;
        public List<String> fields;
    }
}