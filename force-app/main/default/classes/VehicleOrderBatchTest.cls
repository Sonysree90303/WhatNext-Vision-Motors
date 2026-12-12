Get-ChildItem force-app/main/default/objects/Vehicle__c/fields, force-app/main/default/objects/Vehicle_Order__c/fields | Select-Object DirectoryName,Name
@IsTest
private class VehicleOrderBatchTest {

    @IsTest
    static void testBatchConfirmsOrdersAndUpdatesStock() {

        Vehicle__c vehicle = new Vehicle__c(
            Name = 'Test Vehicle',
            Stock_Quantity__c = 2
        );
        insert vehicle;

        List<Vehicle_Order__c> orders =
            new List<Vehicle_Order__c>();

        for (Integer i = 0; i < 2; i++) {
            orders.add(new Vehicle_Order__c(
                Vehicle__c = vehicle.Id,
                Status__c = 'Pending'
            ));
        }

        insert orders;

        Test.startTest();
        Database.executeBatch(new VehicleOrderBatch(), 50);
        Test.stopTest();

        List<Vehicle_Order__c> updatedOrders = [
            SELECT Status__c
            FROM Vehicle_Order__c
            WHERE Vehicle__c = :vehicle.Id
        ];

        Vehicle__c updatedVehicle = [
            SELECT Stock_Quantity__c
            FROM Vehicle__c
            WHERE Id = :vehicle.Id
        ];

        System.assertEquals(2, updatedOrders.size());

        for (Vehicle_Order__c order : updatedOrders) {
            System.assertEquals('Confirmed', order.Status__c);
        }

        System.assertEquals(0, updatedVehicle.Stock_Quantity__c);
    }

    @IsTest
    static void testOutOfStockOrderIsRejected() {

        Vehicle__c vehicle = new Vehicle__c(
            Name = 'Out Of Stock Vehicle',
            Stock_Quantity__c = 0
        );
        insert vehicle;

        Vehicle_Order__c order = new Vehicle_Order__c(
            Vehicle__c = vehicle.Id,
            Status__c = 'Pending'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(order, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
    }
}
