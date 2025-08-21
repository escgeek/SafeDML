@isTest
public class UG_TestFactory {
    // Account
    public static Account createAccount(){
        return createAccount(true);
    }
    public static Account createAccount(Boolean insertFlag){
        String salt = salt();
        //Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Account').getRecordTypeId();
        Account a = new Account(
            Name = salt + ' UG Test Account',
            Type = 'Prospect',
            BillingStreet = salt + ' Market Street',
            BillingCity = 'San Francisco',
            BillingState = 'California',
            BillingPostalCode = '94105',
            BillingCountry = 'United States',
            ShippingStreet = salt + ' Market Street',
            ShippingCity = 'San Francisco',
            ShippingState = 'California',
            ShippingPostalCode = '94105',
            ShippingCountry = 'United States'
        );
        if(insertFlag){
            insert a;
        }
        return a;
    }
    // Contact
    public static Contact createContact(Id accountId){
        return createContact(accountId,true);
    }
    public static Contact createContact(Id accountId, Boolean insertFlag){
        String uniqueLastName = salt() + 'Elwood';
        Contact c = new Contact(
            FirstName = 'Jake',
            LastName = uniqueLastName,
            Email = 'Jake.' + uniqueLastName + '@gmail.com',
            AccountId = accountId,
            MailingStreet = salt() + ' W Addison St',
            MailingCity = 'Chicago',
            MailingState = 'Illinois',
            MailingPostalCode = '60613',
            MailingCountry = 'United States',
            LeadSource = 'Web'
        );
        if(insertFlag){
            insert c;
        }
        return c;
    }
    // Opportunity
    public static Opportunity createOpportunity(Id accountId){
        return createOpportunity(accountId,true);
    }
    public static Opportunity createOpportunity(Id accountId, boolean insertFlag){
        Date closeDate = Date.today().addMonths(1).toStartOfMonth().addDays(-1); // End of the Month
        Opportunity newOpp = new Opportunity(
            Name = 'UG Test Opportunity - ' +  datetime.now().format(),
            AccountId = accountId,
            CloseDate = closeDate,
            StageName = 'Prospecting'
        );
        if(insertFlag){ insert newOpp; }
        return newOpp;
    }
    // Random String
    public static String salt(){
        Datetime uniqueDate = dateTime.now();
        return uniqueDate.format('HHmmss');
    }
}