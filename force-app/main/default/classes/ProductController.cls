public class ProductController {
   
  @AuraEnabled(cacheable=true)
  public static List<Product__c> getProducts() {
    return [SELECT Id, Name, Price__c, Stock__c FROM
Product__c WHERE IsActive= true];
  } 
}

