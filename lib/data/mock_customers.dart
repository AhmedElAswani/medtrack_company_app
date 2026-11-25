import '../models/customer_record.dart';

abstract final class MockCustomers {
  static const records = <CustomerRecord>[
    CustomerRecord(
      id: 'customer-1',
      name: 'Cairo Medical Center',
      address: '26 July St, Cairo',
      city: 'Cairo, Egypt',
      phone: '+20 2 2345 6789',
      email: 'info@cairomed.com',
      isActive: true,
    ),
    CustomerRecord(
      id: 'customer-2',
      name: 'Delta Pharmacy',
      address: 'Tahrir Square, Giza',
      city: 'Giza, Egypt',
      phone: '+20 2 2234 5678',
      email: 'contact@deltapharmacy.com',
      isActive: true,
    ),
    CustomerRecord(
      id: 'customer-3',
      name: 'Modern Pharma',
      address: 'Corniche Road, Alexandria',
      city: 'Alexandria, Egypt',
      phone: '+20 3 3456 7890',
      email: 'hello@modernpharma.com',
      isActive: true,
    ),
    CustomerRecord(
      id: 'customer-4',
      name: 'Health Plus',
      address: 'El Geish Road, Cairo',
      city: 'Cairo, Egypt',
      phone: '+20 2 3345 6789',
      email: 'team@healthplus.com',
      isActive: true,
    ),
    CustomerRecord(
      id: 'customer-5',
      name: 'Pharma Care',
      address: 'Nile Street, Giza',
      city: 'Giza, Egypt',
      phone: '+20 2 4456 7890',
      email: 'care@pharmacare.com',
      isActive: false,
    ),
    CustomerRecord(
      id: 'customer-6',
      name: 'Al Shifa Clinic',
      address: 'University District, Mansoura',
      city: 'Mansoura, Egypt',
      phone: '+20 50 5566 7788',
      email: 'office@alshifa.com',
      isActive: true,
    ),
    CustomerRecord(
      id: 'customer-7',
      name: 'Nile Medical Group',
      address: 'El Haram Street, Giza',
      city: 'Giza, Egypt',
      phone: '+20 2 6677 8899',
      email: 'contact@nilemedical.com',
      isActive: false,
    ),
  ];
}
