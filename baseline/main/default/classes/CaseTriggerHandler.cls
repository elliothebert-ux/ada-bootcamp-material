/**
 * Case routing for the service desk.
 * Sets the case region from the account and puts the case in that region's queue.
 * Cases with no account or no region go to Service General.
 */
public with sharing class CaseTriggerHandler {

    public static void beforeInsert(List<Case> newCases) {
        for (Case c : newCases) {
            String region = 'General';
            if (c.AccountId != null) {
                Account acc = [SELECT Id, Region__c FROM Account WHERE Id = :c.AccountId LIMIT 1];
                if (acc.Region__c != null) {
                    region = acc.Region__c;
                }
            }
            c.Region__c = region;

            Group queue = [
                SELECT Id FROM Group
                WHERE Type = 'Queue' AND DeveloperName = :('Service_' + region)
                LIMIT 1
            ];
            c.OwnerId = queue.Id;
        }
    }
}
