import 'package:uuid/uuid.dart';
import '../models/activity_log_model.dart';
import '../models/load_model.dart';
import '../models/driver_model.dart';
import '../models/company_model.dart';
import '../models/user_model.dart';
import '../core/workflow_engine.dart';
import '../services/database_service.dart';

class SeedService {
  static Future<void> seedDemoData() async {
    // Create demo company
    final company = CompanyModel(
      id: const Uuid().v4().toString(),
      name: 'Demo Trucking Co',
      address: '123 Main St, Anytown',
      phone: '555-1234',
      email: 'info@demotrucking.com',
      dotNumber: '1234567',
      mcNumber: '7654321',
      taxId: '987654321',
      insuranceProvider: 'Demo Insurance',
      insurancePolicyNumber: 'POL123456',
      insuranceExpiry: DateTime(2026, 12, 31),
      isActive: true,
    );
    await DatabaseService.insertCompany(company);

    // Create demo users
    final adminUser = UserModel(
      id: const Uuid().v4().toString(),
      email: 'admin@demotrucking.com',
      name: 'John Admin',
      phone: '555-1111',
      role: UserRole.admin,
      companyId: company.id,
      isActive: true,
    );
    await DatabaseService.insertUser(adminUser);

    final driverUser = UserModel(
      id: const Uuid().v4().toString(),
      email: 'driver@demotrucking.com',
      name: 'Mike Driver',
      phone: '555-2222',
      role: UserRole.driver,
      companyId: company.id,
      isActive: true,
    );
    await DatabaseService.insertUser(driverUser);

    // Create demo driver
    final demoDriver = DriverModel(
      id: const Uuid().v4().toString(),
      userId: adminUser.id,
      name: 'Mike Driver',
      phone: '555-2222',
      email: 'driver@demotrucking.com',
      licenseNumber: 'DL1234567',
      licenseState: 'CA',
      isActive: true,
    );
    await DatabaseService.insertDriver(demoDriver);

    // Create demo loads
    final load1 = LoadModel(
      id: const Uuid().v4().toString(),
      loadNumber: 'LD-20260701-001',
      customerName: 'ABC Corp',
      pickupAddress: '456 Industrial Way',
      deliveryAddress: '789 Distribution Center',
      pickupLat: 37.7749,
      pickupLng: -122.4194,
      deliveryLat: 34.0522,
      deliveryLng: -118.2437,
      pickupWindowStart: DateTime.now().add(const Duration(hours: 2)),
      pickupWindowEnd: DateTime.now().add(const Duration(hours: 6)),
      deliveryWindowStart: DateTime.now().add(const Duration(days: 1)),
      deliveryWindowEnd: DateTime.now().add(const Duration(days: 1, hours: 4)),
      weight: 15000.0,
      commodity: 'General',
      equipmentType: 'Dry Van',
      rate: 2500.0,
      fuelSurcharge: 300.0,
      notes: 'Urgent delivery',
      customerId: adminUser.id,
      status: LoadStatus.assigned,
      assignedDriverId: demoDriver.id,
      assignedDriverName: demoDriver.name,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await DatabaseService.insertLoad(load1);

    // Create demo events
    await DatabaseService.insertActivity(ActivityLogModel(
      id: const Uuid().v4().toString(),
      type: ActivityType.loadCreated,
      title: 'Load Created',
      description: 'New load created in system',
      loadId: load1.id,
      loadNumber: load1.loadNumber,
      createdAt: DateTime.now(),
    ));

    await DatabaseService.insertActivity(ActivityLogModel(
      id: const Uuid().v4().toString(),
      type: ActivityType.loadAssigned,
      title: 'Load Assigned',
      description: 'Load assigned to driver',
      loadId: load1.id,
      loadNumber: load1.loadNumber,
      driverId: demoDriver.id,
      driverName: demoDriver.name,
      createdAt: DateTime.now(),
    ));

    // Simulate unloaded workflow
    final result = await WorkflowEngine.executeUnloadedWorkflow(
      driverId: demoDriver.id,
      loadId: load1.id,
    );

    if (result.success) {
      await DatabaseService.insertActivity(ActivityLogModel(
        id: const Uuid().v4().toString(),
        type: ActivityType.unloadedWorkflowComplete,
        title: 'Unloaded Workflow Completed',
        description: 'Workflow executed successfully',
        createdAt: DateTime.now(),
      ));
    }
  }
}