# SafeDML

![Apex Tests](https://img.shields.io/badge/Apex_Tests-Passing-brightgreen)  
![Coverage](https://img.shields.io/badge/Coverage-100%25-blue)  
![GitHub release](https://img.shields.io/github/v/release/escgeek/UtilityClass)  
![License](https://img.shields.io/github/license/escgeek/UtilityClass)  
![Maintained](https://img.shields.io/badge/Maintained-Yes-green)  

## Overview  
SafeDML is a Salesforce Apex utility that centralizes and streamlines DML operations. Instead of writing repetitive `try/catch` blocks, SafeDML is used to execute inserts, updates, upserts, and deletes while automatically capturing and logging any errors. This makes DML code cleaner, more consistent, and easier to track and manage across an org.  

## Key Features  
- ✅ **Centralized DML handling** – One consistent utility for inserts, updates, deletes, and upserts.  
- ✅ **Automatic error capture** – Errors are collected from database results without explicit `try/catch`.  
- ✅ **Error logging & reporting** – Captured errors can be stored for reporting, monitoring, or triggering follow-up actions.  
- ✅ **Cleaner Apex code** – Reduces boilerplate and repetitive error-handling logic.  
- ✅ **Flexible usage** – Supports chaining multiple DML operations in a single, readable call.  
- ✅ **Proven reliability** – Used across dozens of Salesforce orgs with evolving improvements.  

## Quick Usage Example  

### Old Approach (legacy utility)  
```apex
CPQ_UtilityClass.safeDML(
    quoteUpdateMap.values(), 
    'update', 
    'SBQQ__Quote__c', 
    'CPQ_Flow_GenerateAmendmentQuote.generateAmendmentQuote', 
    'Update the Quote to Primary to force recalc',
    true
); 

CPQ_UtilityClass.safeDML(
    deleteOpportunities, 
    'delete', 
    'Opportunity', 
    'CPQ_Flow_GenerateAmendmentQuote.generateAmendmentQuote', 
    'Delete orphaned opportunities',
    true
); 
// Arguments: Records, DML Type, Object Name, Source Method, Description, CPQ Triggers Enabled/Disabled
```

### New Approach (SafeDML)  
```apex
UG_SafeDML.source('CPQ_Flow_GenerateAmendmentQuote.generateAmendmentQuote')
    .updateRecords(quoteUpdateMap.values())
    .deleteRecords(deleteOpportunities);
```

### Benefits of New Syntax  
- More **readable** and **chainable**  
- Automatically handles **error capture and logging**  
- No need to pass repetitive context parameters for each operation  

## Getting Started  

### Installation  
1. **Clone or download the repo**  
   ```bash
   git clone https://github.com/escgeek/UtilityClass.git
   ```  

2. **Deploy to your Salesforce sandbox**  
   - Use the included `package.xml` file located in the `manifest/` folder.  
   - Example with SFDX:  
     ```bash
     sfdx force:source:deploy -x manifest/package.xml -u <yourSandboxAlias>
     ```  
   - Or with ANT:  
     ```bash
     ant deployCode -Dsf.username=<yourSandboxUser> -Dsf.password=<yourPassword>
     ```  

3. **Run Apex tests**  
   - Make sure the included test class (`UG_UtilityClassTest`) runs successfully in your sandbox.  

4. **Promote to Production**  
   - Use your preferred deployment tool (e.g., Change Sets, Copado, Gearset) to promote to Production. 

### Usage Notes  
- Always install and validate in **sandbox** first.  
- SafeDML can be customized per org if needed (e.g., logging object, error reporting).  
- No functional bugs have been identified, so upgrading is optional if you already use an older version.  

## Versions / Changelog  
- **2019-05-19** – First Iteration  
- **2022-09-22** – Updates for publishing to GitHub  
- **2023-07-12** – Quality of Life updates: Shorter safeDML method, Upsert field support  
- **2023-08-07** – Converted class to Singleton design pattern  

---  
Developed and maintained by: **Eric Clay** (eric@ultrageek.com)  
