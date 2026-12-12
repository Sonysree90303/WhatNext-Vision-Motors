
global class VehicleOrderBatch implements Database.Batchable<sObject> {

    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, Status__c, Vehicle__c
            FROM Vehicle_Order__c
            WHERE Status__c = 'Pending'
            AND Vehicle__c != null
        ]);
    }

    global void execute(
        Database.BatchableContext bc,
        List<Vehicle_Order__c> orderList
    ) {
        Set<Id> vehicleIds = new Set<Id>();

        for (Vehicle_Order__c order : orderList) {
            if (order.Vehicle__c != null) {
                vehicleIds.add(order.Vehicle__c);
            }
        }

        Map<Id, Vehicle__c> vehicleStockMap =
            new Map<Id, Vehicle__c>([
                SELECT Id, Stock_Quantity__c
                FROM Vehicle__c
                WHERE Id IN :vehicleIds
                FOR UPDATE
            ]);

        Map<Id, Integer> ordersToConfirm = new Map<Id, Integer>();
        List<Vehicle_Order__c> ordersToUpdate =
            new List<Vehicle_Order__c>();

        for (Vehicle_Order__c order : orderList) {

            Vehicle__c vehicle = vehicleStockMap.get(order.Vehicle__c);

            if (vehicle != null && vehicle.Stock_Quantity__c != null) {

                Integer confirmedCount =
                    ordersToConfirm.containsKey(order.Vehicle__c)
                    ? ordersToConfirm.get(order.Vehicle__c)
                    : 0;

                if (confirmedCount < vehicle.Stock_Quantity__c) {
                    order.Status__c = 'Confirmed';
                    ordersToUpdate.add(order);

                    ordersToConfirm.put(
                        order.Vehicle__c,
                        confirmedCount + 1
                    );
                }
            }
        }

        if (!ordersToUpdate.isEmpty()) {
            update ordersToUpdate;
        }
    }

    global void finish(Database.BatchableContext bc) {
        System.debug('Vehicle order batch job completed.');
    }
}
