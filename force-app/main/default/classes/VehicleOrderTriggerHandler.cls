
public class VehicleOrderTriggerHandler {

    public static void handleTrigger(
        List<Vehicle_Order__c> newOrders,
        Map<Id, Vehicle_Order__c> oldOrders,
        Boolean isBefore,
        Boolean isAfter,
        Boolean isInsert,
        Boolean isUpdate
       ) {
        if (isBefore && (isInsert || isUpdate)) {
            preventOrderIfOutOfStock(newOrders);
        }

        if (isAfter && (isInsert || isUpdate)) {
            updateStockOnOrderConfirmation(newOrders, oldOrders, isInsert);
        }
    }

    private static void updateStockOnOrderConfirmation(
        List<Vehicle_Order__c> orders,
        Map<Id, Vehicle_Order__c> oldOrders,
        Boolean isInsert
    ) {
        Map<Id, List<Vehicle_Order__c>> ordersByVehicle =
            new Map<Id, List<Vehicle_Order__c>>();

        for (Vehicle_Order__c order : orders) {

            Boolean newlyConfirmed = order.Status__c == 'Confirmed';

            if (!isInsert && oldOrders != null) {
                Vehicle_Order__c oldOrder = oldOrders.get(order.Id);

                newlyConfirmed = newlyConfirmed &&
                    oldOrder.Status__c != 'Confirmed';
            }

            if (newlyConfirmed && order.Vehicle__c != null) {
                if (!ordersByVehicle.containsKey(order.Vehicle__c)) {
                    ordersByVehicle.put(
                        order.Vehicle__c,
                        new List<Vehicle_Order__c>()
                    );
                }

                ordersByVehicle.get(order.Vehicle__c).add(order);
            }
        }

        if (ordersByVehicle.isEmpty()) {
            return;
        }

        List<Vehicle__c> vehiclesToUpdate = new List<Vehicle__c>();

        Map<Id, Vehicle__c> vehicleMap = new Map<Id, Vehicle__c>([
            SELECT Id, Stock_Quantity__c
            FROM Vehicle__c
            WHERE Id IN :ordersByVehicle.keySet()
            FOR UPDATE
        ]);

        for (Id vehicleId : ordersByVehicle.keySet()) {

            List<Vehicle_Order__c> vehicleOrders =
                ordersByVehicle.get(vehicleId);

            Vehicle__c vehicle = vehicleMap.get(vehicleId);

            if (vehicle == null ||
                vehicle.Stock_Quantity__c == null ||
                vehicle.Stock_Quantity__c < vehicleOrders.size()) {

                for (Vehicle_Order__c order : vehicleOrders) {
                    order.addError(
                        'Insufficient vehicle stock. Order cannot be confirmed.'
                    );
                }

            } else {
                vehicle.Stock_Quantity__c -= vehicleOrders.size();
                vehiclesToUpdate.add(vehicle);
            }
        }

        if (!vehiclesToUpdate.isEmpty()) {
            update vehiclesToUpdate;
        }
    }
           private static void preventOrderIfOutOfStock(
        List<Vehicle_Order__c> orders
    ) {
        Set<Id> vehicleIds = new Set<Id>();

        for (Vehicle_Order__c order : orders) {
            if (order.Vehicle__c != null) {
                vehicleIds.add(order.Vehicle__c);
            }
        }

        if (vehicleIds.isEmpty()) {
            return;
        }

        Map<Id, Vehicle__c> vehicleMap = new Map<Id, Vehicle__c>([
            SELECT Id, Stock_Quantity__c
            FROM Vehicle__c
            WHERE Id IN :vehicleIds
        ]);

        for (Vehicle_Order__c order : orders) {
            Vehicle__c vehicle = vehicleMap.get(order.Vehicle__c);

            if (
                vehicle != null &&
                (vehicle.Stock_Quantity__c == null ||
                 vehicle.Stock_Quantity__c <= 0)
            ) {
                order.addError(
                    'This vehicle is out of stock. Order cannot be placed.'
                );
            }
        }
    }
}
