// Checks one BrightRoof bootcamp org. Read-only: it changes nothing.
// Each result is a debug line: CHECK <name> PASS, FAIL or INFO - <detail>

void report(String name, Boolean ok, String detail) {
    System.debug('CHECK ' + name + ' ' + (ok ? 'PASS' : 'FAIL') + ' - ' + detail);
}

Organization org = [SELECT Name, OrganizationType, IsSandbox, TrialExpirationDate FROM Organization LIMIT 1];
System.debug('CHECK org INFO - ' + org.OrganizationType + (org.TrialExpirationDate != null ? ', expires ' + org.TrialExpirationDate.date() : ''));

Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
report('quotes-enabled', gd.containsKey('quote'), gd.containsKey('quote') ? 'Quote object available' : 'turn on Quotes (org-settings)');
report('entitlements-enabled', gd.containsKey('entitlement'), gd.containsKey('entitlement') ? 'Entitlement object available' : 'turn on Entitlements (org-settings)');

Boolean regionField = Schema.SObjectType.Account.fields.getMap().containsKey('region__c');
report('baseline-fields', regionField && Schema.SObjectType.Case.fields.getMap().containsKey('category__c'),
    'Account.Region__c and Case.Category__c');
Integer queues = [SELECT COUNT() FROM Group WHERE Type = 'Queue' AND DeveloperName LIKE 'Service_%'];
report('baseline-queues', queues == 4, queues + ' of 4 service queues');
List<ApexTrigger> trg = [SELECT Status FROM ApexTrigger WHERE Name = 'CaseTrigger'];
report('baseline-trigger', !trg.isEmpty() && trg[0].Status == 'Active', trg.isEmpty() ? 'CaseTrigger missing' : 'CaseTrigger ' + trg[0].Status);
List<FlowDefinitionView> fl = [SELECT IsActive FROM FlowDefinitionView WHERE ApiName = 'Case_Set_Priority'];
report('baseline-flow', !fl.isEmpty() && fl[0].IsActive, fl.isEmpty() ? 'Case_Set_Priority missing' : (fl[0].IsActive ? 'Case_Set_Priority active' : 'Case_Set_Priority inactive'));
Boolean rt = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().containsKey('Support');
report('baseline-record-type', rt, 'Case record type Support');
Integer psa = [SELECT COUNT() FROM PermissionSetAssignment WHERE PermissionSet.Name = 'Service_Desk_Power' AND AssigneeId = :UserInfo.getUserId()];
report('permset-assigned', psa == 1, psa == 1 ? 'Service Desk Power assigned to you' : 'assign Service Desk Power to yourself');

Set<String> seedNames = new Set<String>{'Henderson Residence','Henderson Holdings LLC','Alvarado Residence','Northgate Elementary School','Okonjo Residence','Brannigan Residence','Southfield Distribution Center','Lindgren Residence','Tavares Residence','Harbor View Storage','Coastline Marine Supply','Riverbend Residence'};
{
    Integer acc = [SELECT COUNT() FROM Account WHERE Name IN :seedNames];
    report('seed-accounts', acc == 12, acc + ' of 12 seed accounts');
    Integer cs = [SELECT COUNT() FROM Case WHERE Account.Name IN :seedNames];
    report('seed-cases', cs == 24, cs + ' of 24 seed cases');
}
Integer prods = [SELECT COUNT() FROM PricebookEntry WHERE Product2.ProductCode LIKE 'PKG-%' AND Pricebook2.IsStandard = true AND IsActive = true];
report('seed-products', prods == 7, prods + ' of 7 packages in the standard price book');

for (UserLicense ul : [SELECT Name, TotalLicenses, UsedLicenses FROM UserLicense WHERE Name IN ('Salesforce', 'Salesforce Platform')]) {
    System.debug('CHECK licenses-' + ul.Name.replace(' ', '-').toLowerCase() + ' INFO - ' + (ul.TotalLicenses - ul.UsedLicenses) + ' of ' + ul.TotalLicenses + ' free');
}
