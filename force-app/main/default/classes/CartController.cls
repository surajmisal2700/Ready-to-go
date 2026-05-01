
public with sharing class CartController {

    @AuraEnabled
    public static SObject addToCart(Id productId, Integer quantity) {
        Product__c prod = [SELECT Id, Name, Price__c, Stock__c FROM Product__c WHERE Id = :productId LIMIT 1];
        if (prod.Stock__c < quantity) {
            throw new AuraHandledException('Sorry! Not enough stock available.');
        }
        Cart__c cart = getOrCreateCart();
        Schema.SObjectType cartItemType = Schema.getGlobalDescribe().get('Cart_Item__c');
        SObject item = cartItemType.newSObject();
        item.put('Cart__c', cart.Id);
        item.put('Product__c', productId);
        item.put('Quantity__c', quantity);
        item.put('Unit_Price__c', prod.Price__c);
        insert item;
        return item;
    }

    @AuraEnabled(cacheable=true)
    public static List<SObject> getCart() {
        Id userId = UserInfo.getUserId();
        List<Cart__c> carts = [SELECT Id FROM Cart__c WHERE Status__c = 'Active' AND OwnerId = :userId LIMIT 1];
        if (carts.isEmpty()) return new List<SObject>();
        String query = 'SELECT Id, Quantity__c, Unit_Price__c, Total_Price__c, '
                     + 'Product__r.Name, Product__r.Image_URL__c, Product__r.Category__c '
                     + 'FROM Cart_Item__c WHERE Cart__c = \'' + String.escapeSingleQuotes(carts[0].Id) + '\' ORDER BY CreatedDate ASC';
        return Database.query(query);
    }

    @AuraEnabled
    public static void removeFromCart(Id itemId) {
        String query = 'SELECT Id FROM Cart_Item__c WHERE Id = \'' + String.escapeSingleQuotes(itemId) + '\' LIMIT 1';
        SObject item = Database.query(query);
        delete item;
    }

    private static Cart__c getOrCreateCart() {
        Id userId = UserInfo.getUserId();
        List<Cart__c> existing = [SELECT Id FROM Cart__c WHERE Status__c = 'Active' AND OwnerId = :userId LIMIT 1];
        if (!existing.isEmpty()) return existing[0];
        Cart__c newCart = new Cart__c(Status__c = 'Active');
        insert newCart;
        return newCart;
    }
}
