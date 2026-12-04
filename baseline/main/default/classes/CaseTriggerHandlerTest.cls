@isTest
private class CaseTriggerHandlerTest {

    @isTest
    static void routesCaseToAccountRegionQueue() {
        Account a = new Account(Name = 'Test Account', Region__c = 'North');
        insert a;

        Case c = new Case(Subject = 'Test case', AccountId = a.Id);
        insert c;

        c = [SELECT Region__c, OwnerId FROM Case WHERE Id = :c.Id];
        Group q = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Service_North'];
        System.assertEquals('North', c.Region__c);
        System.assertEquals(q.Id, c.OwnerId);
    }

    @isTest
    static void caseWithoutAccountGoesToGeneral() {
        Case c = new Case(Subject = 'No account');
        insert c;

        c = [SELECT Region__c, OwnerId FROM Case WHERE Id = :c.Id];
        Group q = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Service_General'];
        System.assertEquals('General', c.Region__c);
        System.assertEquals(q.Id, c.OwnerId);
    }
}
