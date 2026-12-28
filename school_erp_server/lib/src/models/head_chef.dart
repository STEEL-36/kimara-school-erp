class MealPlanEntry {
  const MealPlanEntry({
    required this.id,
    required this.mealDate,
    required this.mealType,
    required this.menuItems,
    required this.expectedStudents,
    required this.status,
  });

  final String id;
  final String mealDate;
  final String mealType;
  final List<String> menuItems;
  final int expectedStudents;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mealDate': mealDate,
        'mealType': mealType,
        'menuItems': menuItems,
        'expectedStudents': expectedStudents,
        'status': status,
      };

  factory MealPlanEntry.fromJson(Map<String, dynamic> json) => MealPlanEntry(
        id: json['id'] as String? ?? '',
        mealDate: json['mealDate'] as String? ?? '',
        mealType: json['mealType'] as String? ?? '',
        menuItems: (json['menuItems'] as List<dynamic>? ?? []).cast<String>(),
        expectedStudents: json['expectedStudents'] as int? ?? 0,
        status: json['status'] as String? ?? 'SCHEDULED',
      );
}

class KitchenMenu {
  const KitchenMenu({
    required this.id,
    required this.name,
    required this.mealCategory,
    required this.ingredients,
    required this.nutritionalInfo,
  });

  final String id;
  final String name;
  final String mealCategory;
  final List<String> ingredients;
  final String nutritionalInfo;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mealCategory': mealCategory,
        'ingredients': ingredients,
        'nutritionalInfo': nutritionalInfo,
      };

  factory KitchenMenu.fromJson(Map<String, dynamic> json) => KitchenMenu(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        mealCategory: json['mealCategory'] as String? ?? '',
        ingredients: (json['ingredients'] as List<dynamic>? ?? []).cast<String>(),
        nutritionalInfo: json['nutritionalInfo'] as String? ?? '',
      );
}

class SpecialDietRecord {
  const SpecialDietRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.dietType,
    required this.restrictions,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String dietType;
  final String restrictions;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'dietType': dietType,
        'restrictions': restrictions,
        'status': status,
      };

  factory SpecialDietRecord.fromJson(Map<String, dynamic> json) => SpecialDietRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        dietType: json['dietType'] as String? ?? '',
        restrictions: json['restrictions'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class KitchenInventoryItem {
  const KitchenInventoryItem({
    required this.id,
    required this.itemName,
    required this.currentQuantity,
    required this.unit,
    required this.expiryDate,
    required this.status,
  });

  final String id;
  final String itemName;
  final double currentQuantity;
  final String unit;
  final String expiryDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'currentQuantity': currentQuantity,
        'unit': unit,
        'expiryDate': expiryDate,
        'status': status,
      };

  factory KitchenInventoryItem.fromJson(Map<String, dynamic> json) => KitchenInventoryItem(
        id: json['id'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        currentQuantity: (json['currentQuantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? '',
        expiryDate: json['expiryDate'] as String? ?? '',
        status: json['status'] as String? ?? 'IN_STOCK',
      );
}

class IngredientUsageRecord {
  const IngredientUsageRecord({
    required this.id,
    required this.itemName,
    required this.quantityUsed,
    required this.unit,
    required this.usageType,
    required this.usageDate,
    required this.notes,
  });

  final String id;
  final String itemName;
  final double quantityUsed;
  final String unit;
  final String usageType;
  final String usageDate;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'quantityUsed': quantityUsed,
        'unit': unit,
        'usageType': usageType,
        'usageDate': usageDate,
        'notes': notes,
      };

  factory IngredientUsageRecord.fromJson(Map<String, dynamic> json) => IngredientUsageRecord(
        id: json['id'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        quantityUsed: (json['quantityUsed'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? '',
        usageType: json['usageType'] as String? ?? 'DAILY',
        usageDate: json['usageDate'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class KitchenStockRequest {
  const KitchenStockRequest({
    required this.id,
    required this.item,
    required this.quantity,
    required this.unit,
    required this.reason,
    required this.status,
    required this.requestDate,
  });

  final String id;
  final String item;
  final double quantity;
  final String unit;
  final String reason;
  final String status;
  final String requestDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'item': item,
        'quantity': quantity,
        'unit': unit,
        'reason': reason,
        'status': status,
        'requestDate': requestDate,
      };

  factory KitchenStockRequest.fromJson(Map<String, dynamic> json) => KitchenStockRequest(
        id: json['id'] as String? ?? '',
        item: json['item'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
        requestDate: json['requestDate'] as String? ?? '',
      );
}

class KitchenStaffMember {
  const KitchenStaffMember({
    required this.id,
    required this.fullName,
    required this.role,
    required this.shift,
    required this.duty,
    required this.status,
  });

  final String id;
  final String fullName;
  final String role;
  final String shift;
  final String duty;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'role': role,
        'shift': shift,
        'duty': duty,
        'status': status,
      };

  factory KitchenStaffMember.fromJson(Map<String, dynamic> json) => KitchenStaffMember(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        role: json['role'] as String? ?? '',
        shift: json['shift'] as String? ?? '',
        duty: json['duty'] as String? ?? '',
        status: json['status'] as String? ?? 'ON_DUTY',
      );
}

class FoodPreparationRecord {
  const FoodPreparationRecord({
    required this.id,
    required this.mealType,
    required this.menuItems,
    required this.preparationTime,
    required this.servingTime,
    required this.status,
  });

  final String id;
  final String mealType;
  final List<String> menuItems;
  final String preparationTime;
  final String servingTime;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mealType': mealType,
        'menuItems': menuItems,
        'preparationTime': preparationTime,
        'servingTime': servingTime,
        'status': status,
      };

  factory FoodPreparationRecord.fromJson(Map<String, dynamic> json) => FoodPreparationRecord(
        id: json['id'] as String? ?? '',
        mealType: json['mealType'] as String? ?? '',
        menuItems: (json['menuItems'] as List<dynamic>? ?? []).cast<String>(),
        preparationTime: json['preparationTime'] as String? ?? '',
        servingTime: json['servingTime'] as String? ?? '',
        status: json['status'] as String? ?? 'IN_PROGRESS',
      );
}

class HygieneInspectionRecord {
  const HygieneInspectionRecord({
    required this.id,
    required this.inspectionDate,
    required this.kitchenCleanliness,
    required this.staffHygiene,
    required this.equipmentCleanliness,
    required this.storageConditions,
    required this.complianceStatus,
    required this.notes,
  });

  final String id;
  final String inspectionDate;
  final String kitchenCleanliness;
  final String staffHygiene;
  final String equipmentCleanliness;
  final String storageConditions;
  final String complianceStatus;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'inspectionDate': inspectionDate,
        'kitchenCleanliness': kitchenCleanliness,
        'staffHygiene': staffHygiene,
        'equipmentCleanliness': equipmentCleanliness,
        'storageConditions': storageConditions,
        'complianceStatus': complianceStatus,
        'notes': notes,
      };

  factory HygieneInspectionRecord.fromJson(Map<String, dynamic> json) => HygieneInspectionRecord(
        id: json['id'] as String? ?? '',
        inspectionDate: json['inspectionDate'] as String? ?? '',
        kitchenCleanliness: json['kitchenCleanliness'] as String? ?? '',
        staffHygiene: json['staffHygiene'] as String? ?? '',
        equipmentCleanliness: json['equipmentCleanliness'] as String? ?? '',
        storageConditions: json['storageConditions'] as String? ?? '',
        complianceStatus: json['complianceStatus'] as String? ?? 'COMPLIANT',
        notes: json['notes'] as String? ?? '',
      );
}

class KitchenEquipment {
  const KitchenEquipment({
    required this.id,
    required this.name,
    required this.equipmentType,
    required this.status,
    required this.lastMaintenanceDate,
  });

  final String id;
  final String name;
  final String equipmentType;
  final String status;
  final String lastMaintenanceDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'equipmentType': equipmentType,
        'status': status,
        'lastMaintenanceDate': lastMaintenanceDate,
      };

  factory KitchenEquipment.fromJson(Map<String, dynamic> json) => KitchenEquipment(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        equipmentType: json['equipmentType'] as String? ?? '',
        status: json['status'] as String? ?? 'OPERATIONAL',
        lastMaintenanceDate: json['lastMaintenanceDate'] as String? ?? '',
      );
}

class MealServiceRecord {
  const MealServiceRecord({
    required this.id,
    required this.mealType,
    required this.mealsPrepared,
    required this.mealsServed,
    required this.leftoverQuantity,
    required this.serviceDate,
  });

  final String id;
  final String mealType;
  final int mealsPrepared;
  final int mealsServed;
  final double leftoverQuantity;
  final String serviceDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mealType': mealType,
        'mealsPrepared': mealsPrepared,
        'mealsServed': mealsServed,
        'leftoverQuantity': leftoverQuantity,
        'serviceDate': serviceDate,
      };

  factory MealServiceRecord.fromJson(Map<String, dynamic> json) => MealServiceRecord(
        id: json['id'] as String? ?? '',
        mealType: json['mealType'] as String? ?? '',
        mealsPrepared: json['mealsPrepared'] as int? ?? 0,
        mealsServed: json['mealsServed'] as int? ?? 0,
        leftoverQuantity: (json['leftoverQuantity'] as num?)?.toDouble() ?? 0,
        serviceDate: json['serviceDate'] as String? ?? '',
      );
}

class WastageRecord {
  const WastageRecord({
    required this.id,
    required this.wastageType,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.reason,
    required this.recordDate,
  });

  final String id;
  final String wastageType;
  final String itemName;
  final double quantity;
  final String unit;
  final String reason;
  final String recordDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'wastageType': wastageType,
        'itemName': itemName,
        'quantity': quantity,
        'unit': unit,
        'reason': reason,
        'recordDate': recordDate,
      };

  factory WastageRecord.fromJson(Map<String, dynamic> json) => WastageRecord(
        id: json['id'] as String? ?? '',
        wastageType: json['wastageType'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        recordDate: json['recordDate'] as String? ?? '',
      );
}

class KitchenCommunication {
  const KitchenCommunication({
    required this.id,
    required this.recipient,
    required this.subject,
    required this.message,
    required this.communicationType,
    required this.sentDate,
  });

  final String id;
  final String recipient;
  final String subject;
  final String message;
  final String communicationType;
  final String sentDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipient': recipient,
        'subject': subject,
        'message': message,
        'communicationType': communicationType,
        'sentDate': sentDate,
      };

  factory KitchenCommunication.fromJson(Map<String, dynamic> json) => KitchenCommunication(
        id: json['id'] as String? ?? '',
        recipient: json['recipient'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        communicationType: json['communicationType'] as String? ?? 'STOCK_REQUEST',
        sentDate: json['sentDate'] as String? ?? '',
      );
}
