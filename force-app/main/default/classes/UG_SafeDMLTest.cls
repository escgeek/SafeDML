@isTest
public class UG_SafeDMLTest {
    // Test safeDML
    @isTest public static void safeDMLTest(){
        // Create Record
        Account a = UG_TestFactory.createAccount(false);
        String accountName = a.Name;
        String errorAccountName = '========================================================================================================String longer than 255 characters=======================================================================================================================';
        List<Account> accountList = new List<Account>{a};
        // Test Tests
        test.startTest();
        // Insert Record
        UG_SafeDML.source('UG_SafeDMLTest').insertRecords(a);
        // Update Record
        UG_SafeDML.source('UG_SafeDMLTest').updateRecords(a);
        // Upsert Record
        UG_SafeDML.source('UG_SafeDMLTest').upsertRecords(a);
        // Upsert Record with Key
        UG_SafeDML.source('UG_SafeDMLTest').upsertField('Id').upsertRecords(a);
        // Delete Record
        UG_SafeDML.source('UG_SafeDMLTest').deleteRecords(a);
        // Undelete Record
        UG_SafeDML.source('UG_SafeDMLTest').undeleteRecords(a);
        // Throw 1 DML error with custom error message
        a.Name = errorAccountName;
        UG_SafeDML.source('UG_SafeDMLTest').errorMessage('Test Error Message').updateRecords(accountList);
        a.Name = accountName;
        // Update record with extra options
        UG_SafeDML testRecord = UG_SafeDML.source('UG_SafeDMLTest')
            .sourceObject('Account')
            .disableCPQTriggers()
            .returnResults()
            .updateRecords(accountList);
        test.stopTest();
        // Validations
        // Created, updated, deleted. Should be zero (0)
        Integer accountCount = [SELECT count() FROM Account];
        // Error count should be 1 from the upsert
        Integer errorCount = [SELECT count() FROM SafeDML_Errors__c];
        for(SafeDML_Errors__c cpqError : [SELECT Error_Message__c FROM SafeDML_Errors__c]){
            System.debug('el.Error_Message__c: ' + cpqError.Error_Message__c);
        }
        Assert.areEqual(1, accountCount, 'There should be 1 accounts after creating, updating, deleting, and then undeleting Account record');
        Assert.areEqual(1, errorCount, 'safeDML should throw 1 error and created 1 error record');
    }
    // Expanded Tests
    @isTest public static void multipleSafeDMLTest(){
        // Create Record
        Account a = UG_TestFactory.createAccount(true);
        List<Contact> contactList = new List<Contact>{UG_TestFactory.createContact(a.Id, false)};
        List<Opportunity> opportunityList = new List<Opportunity>{UG_TestFactory.createOpportunity(a.Id, false)};
        // Test Tests
        test.startTest();
        // Insert Record
        UG_SafeDML.source('UG_SafeDMLTest')
            .insertRecords(contactList)
            .insertRecords(opportunityList)
            .updateRecords(contactList);
        test.stopTest();
        // Validations
        // Created, updated, deleted. Should be zero (0)
        Integer contactCount = [SELECT count() FROM Contact];
        Integer opportunityCount = [SELECT count() FROM Opportunity];
        Assert.areEqual(1, contactCount);
        Assert.areEqual(1, opportunityCount);
    }
}