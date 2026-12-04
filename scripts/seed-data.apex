// BrightRoof Solar seed data. Fictional company, people, addresses and prices.
// Safe to run more than once: it stops if the seed accounts already exist.
// Run after the baseline is deployed and Service Desk Power is assigned to you.

if ([SELECT COUNT() FROM Account WHERE AccountNumber LIKE 'BRS-%'] > 0) {
    System.debug('SEED skipped - seed data already present');
    return;
}

// Accounts: name, region (blank = no region), street, city, postal code, type
List<List<String>> rows = new List<List<String>>{
    new List<String>{'Henderson Residence', 'North', '210 Main St', 'Durham', '27701', 'Residential'},
    new List<String>{'Henderson Holdings LLC', 'North', '400 Main St', 'Raleigh', '27601', 'Commercial'},
    new List<String>{'Alvarado Residence', 'North', '118 Oak Ave', 'Raleigh', '27601', 'Residential'},
    new List<String>{'Northgate Elementary School', 'North', '900 School Rd', 'Durham', '27701', 'Commercial'},
    new List<String>{'Okonjo Residence', 'South', '75 Pine St', 'Fayetteville', '28301', 'Residential'},
    new List<String>{'Brannigan Residence', 'South', '312 Elm St', 'Lumberton', '28358', 'Residential'},
    new List<String>{'Southfield Distribution Center', 'South', '1500 Commerce Dr', 'Fayetteville', '28301', 'Commercial'},
    new List<String>{'Lindgren Residence', 'Coastal', '44 Harbor Dr', 'Wilmington', '28401', 'Residential'},
    new List<String>{'Tavares Residence', 'Coastal', '19 Bay St', 'Morehead City', '28557', 'Residential'},
    new List<String>{'Harbor View Storage', 'Coastal', '600 Port Rd', 'Wilmington', '28401', 'Commercial'},
    new List<String>{'Coastline Marine Supply', 'Coastal', '82 Waterfront Ave', 'Morehead City', '28557', 'Commercial'},
    new List<String>{'Riverbend Residence', null, '7 River Ln', 'New Bern', '28560', 'Residential'}
};

List<Account> accounts = new List<Account>();
for (List<String> r : rows) {
    accounts.add(new Account(
        AccountNumber = 'BRS-' + String.valueOf(accounts.size() + 1).leftPad(2, '0'),
        Name = r[0], Region__c = r[1], BillingStreet = r[2], BillingCity = r[3],
        BillingState = 'North Carolina', BillingPostalCode = r[4], BillingCountry = 'United States',
        Type = 'Customer', Industry = (r[5] == 'Commercial' ? 'Other' : null),
        Description = 'BrightRoof seed data'
    ));
}
insert accounts;

List<Contact> contacts = new List<Contact>();
List<String> firstNames = new List<String>{'Maya', 'Derek', 'Lucia', 'Paul', 'Ngozi', 'Kevin', 'Rachel', 'Erik', 'Joana', 'Simone', 'Victor', 'Hannah'};
for (Integer i = 0; i < accounts.size(); i++) {
    String last = accounts[i].Name.split(' ')[0];
    contacts.add(new Contact(
        AccountId = accounts[i].Id, FirstName = firstNames[i], LastName = last,
        Email = firstNames[i].toLowerCase() + '.' + last.toLowerCase() + '@example.com',
        Phone = '555-01' + String.valueOf(10 + i)
    ));
}
insert contacts;

// Existing service desk cases (from before the project)
Id supportRt = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Support').getRecordTypeId();
List<String> categories = new List<String>{'Install Problem', 'Warranty Claim', 'General'};
List<String> statuses = new List<String>{'New', 'In Progress', 'Awaiting Customer', 'Closed'};
List<String> subjects = new List<String>{
    'Inverter showing fault light', 'Panel loose after storm', 'Question about monthly bill',
    'Leak near roof penetration', 'Monitoring app not updating', 'Request copy of install paperwork'
};
List<String> origins = new List<String>{'Phone', 'Email', 'Web'};
List<Case> cases = new List<Case>();
for (Integer i = 0; i < 24; i++) {
    Integer a = Math.mod(i, accounts.size());
    cases.add(new Case(
        RecordTypeId = supportRt, AccountId = accounts[a].Id, ContactId = contacts[a].Id,
        Subject = subjects[Math.mod(i, subjects.size())],
        Category__c = categories[Math.mod(i, categories.size())],
        Status = statuses[Math.mod(i, statuses.size())],
        Origin = origins[Math.mod(i, origins.size())]
    ));
}
insert cases;

// Products and the standard price book: system packages (fictional training prices)
Pricebook2 std = [SELECT Id, IsActive FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
if (!std.IsActive) { std.IsActive = true; update std; }
List<List<Object>> pkgs = new List<List<Object>>{
    new List<Object>{'Residential 6 kW Package', 'PKG-RES-06', 'Residential Package', 15000},
    new List<Object>{'Residential 8 kW Package', 'PKG-RES-08', 'Residential Package', 19500},
    new List<Object>{'Residential 10 kW Package', 'PKG-RES-10', 'Residential Package', 24000},
    new List<Object>{'Residential 12 kW Package', 'PKG-RES-12', 'Residential Package', 28500},
    new List<Object>{'Residential 15 kW Package', 'PKG-RES-15', 'Residential Package', 35000},
    new List<Object>{'Commercial 25 kW Package', 'PKG-COM-25', 'Commercial Package', 55000},
    new List<Object>{'Commercial 50 kW Package', 'PKG-COM-50', 'Commercial Package', 105000}
};
List<Product2> products = new List<Product2>();
for (List<Object> p : pkgs) {
    products.add(new Product2(Name = (String) p[0], ProductCode = (String) p[1], Family = (String) p[2], IsActive = true));
}
insert products;
List<PricebookEntry> entries = new List<PricebookEntry>();
for (Integer i = 0; i < products.size(); i++) {
    entries.add(new PricebookEntry(Pricebook2Id = std.Id, Product2Id = products[i].Id,
        UnitPrice = (Integer) pkgs[i][3], IsActive = true));
}
insert entries;

System.debug('SEED done - ' + accounts.size() + ' accounts, ' + contacts.size() + ' contacts, '
    + cases.size() + ' cases, ' + products.size() + ' products');
