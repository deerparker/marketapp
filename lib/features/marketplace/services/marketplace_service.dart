import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants.dart';
import '../marketplace_provider.dart';
import '../models/fulfillment_journey.dart';

abstract class MarketplaceService {
  Future<List<Product>> getProducts();
  Future<FulfillmentJourney?> getFulfillmentJourney(String sellerId);
}

class StubMarketplaceService implements MarketplaceService {
  @override
  Future<List<Product>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      // -- Buying a House --
      Product(
        id: 'svc_house_1',
        title: 'Mortgage Broker Consultation',
        description:
            'Expert advice on finding the best mortgage rates and terms for your new home.',
        price: 0, // Free consultation
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_mortgage_1',
          name: 'Prime Mortgages',
          location: 'New York, NY',
          rating: 4.9,
          reviewCount: 320,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1560518883-ce09059eeffa?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['finance', 'housing', 'consultation'],
        rating: 4.9,
        reviewCount: 85,
      ),
      Product(
        id: 'svc_house_2',
        title: 'Full Service Moving Package',
        description:
            'Professional packing, moving, and unpacking services for 3-4 bedroom homes.',
        price: 150000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_movers_1',
          name: 'Smooth Moves',
          location: 'Chicago, IL',
          rating: 4.7,
          reviewCount: 220,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1600585152220-90363fe7e115?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['housing', 'moving', 'service'],
        rating: 4.7,
        reviewCount: 45,
      ),
      Product(
        id: 'svc_house_3',
        title: 'Real Estate Legal Review',
        description:
            'Comprehensive review of property contracts and closing documents.',
        price: 75000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_legal_1',
          name: 'Metro Law Partners',
          location: 'Boston, MA',
          rating: 4.8,
          reviewCount: 150,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1589829085413-56de8ae18c73?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['legal', 'housing'],
        rating: 4.8,
        reviewCount: 32,
      ),

      // -- Having a Baby --
      Product(
        id: 'svc_baby_1',
        title: 'Nursery Design Service',
        description:
            'Custom interior design for your baby\'s nursery including furniture selection.',
        price: 50000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_design_1',
          name: 'Little Nest Interiors',
          location: 'Portland, OR',
          rating: 4.9,
          reviewCount: 88,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1522771753035-4a53c9d292da?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['family', 'design', 'baby'],
        rating: 4.9,
        reviewCount: 24,
      ),
      Product(
        id: 'svc_baby_2',
        title: 'Newborn Photography Session',
        description:
            '2-hour professional photo session with 20 edited digital images.',
        price: 35000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_photo_1',
          name: 'Memories Studio',
          location: 'Los Angeles, CA',
          rating: 4.8,
          reviewCount: 410,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['photography', 'family', 'baby'],
        rating: 4.8,
        reviewCount: 112,
      ),

      // -- Getting Married --
      Product(
        id: 'svc_wedding_1',
        title: 'Full Wedding Planning',
        description:
            'End-to-end wedding planning service including vendor management and day-of coordination.',
        price: 350000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_wedding_1',
          name: 'Bliss Events',
          location: 'Miami, FL',
          rating: 5.0,
          reviewCount: 95,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1519225468359-69431d2d338d?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['events', 'wedding', 'planning'],
        rating: 5.0,
        reviewCount: 45,
      ),
      Product(
        id: 'svc_wedding_2',
        title: 'Custom Floral Arrangements',
        description: 'Bespoke floral design for weddings and special events.',
        price: 120000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_florist_1',
          name: 'Blooms & Co',
          location: 'Seattle, WA',
          rating: 4.7,
          reviewCount: 180,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1526047932273-341f2a7631f9?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['events', 'wedding', 'decoration'],
        rating: 4.7,
        reviewCount: 68,
      ),

      // -- Retirement --
      Product(
        id: 'svc_retire_1',
        title: 'Retirement Financial Plan',
        description:
            'Comprehensive analysis of your assets and retirement goals.',
        price: 100000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_advisor_1',
          name: 'Future Wealth Partners',
          location: 'Denver, CO',
          rating: 4.9,
          reviewCount: 150,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['finance', 'planning', 'retirement'],
        rating: 4.9,
        reviewCount: 42,
      ),

      // -- Starting Business --
      Product(
        id: 'svc_business_1',
        title: 'LLC Formation Package',
        description: 'Complete service to register your new business entity.',
        price: 29900,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_legal_2',
          name: 'Startup Legal',
          location: 'San Francisco, CA',
          rating: 4.6,
          reviewCount: 500,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1507679799987-c73779587ccf?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['business', 'legal', 'startup'],
        rating: 4.6,
        reviewCount: 120,
      ),
      Product(
        id: 'svc_business_2',
        title: 'Business Branding Kit',
        description: 'Logo design, color palette, and brand guidelines.',
        price: 85000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_design_2',
          name: 'Creative Minds',
          location: 'Austin, TX',
          rating: 4.8,
          reviewCount: 300,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1434030216411-0b793f4b4173?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['business', 'design', 'marketing'],
        rating: 4.8,
        reviewCount: 95,
      ),

      // -- University / School --
      Product(
        id: 'svc_edu_1',
        title: 'College Admissions Consulting',
        description: 'Guidance on university applications and essay writing.',
        price: 200000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_edu_1',
          name: 'Ivy Prep',
          location: 'Boston, MA',
          rating: 4.9,
          reviewCount: 88,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['education', 'university', 'consulting'],
        rating: 4.9,
        reviewCount: 35,
      ),
      Product(
        id: 'svc_edu_2',
        title: 'Back-to-School Supply Bundle',
        description:
            'Complete set of notebooks, pens, and essentials for the new year.',
        price: 4500,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_stationery_1',
          name: 'School Essentials',
          location: 'Chicago, IL',
          rating: 4.5,
          reviewCount: 1500,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1456735190827-d1261f7add50?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['education', 'Product', 'school'],
        rating: 4.5,
        reviewCount: 410,
      ),

      // -- Buying Car --
      Product(
        id: 'svc_car_1',
        title: 'Pre-Purchase Car Inspection',
        description: 'Detailed mechanical inspection for used vehicles.',
        price: 15000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_mechanic_1',
          name: 'AutoCheck Pros',
          location: 'Detroit, MI',
          rating: 4.8,
          reviewCount: 650,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1487754180451-c456f719a1fc?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['automotive', 'service', 'car'],
        rating: 4.8,
        reviewCount: 220,
      ),

      // -- Getting Fit --
      Product(
        id: 'svc_fit_1',
        title: 'Personal Training (10 Sessions)',
        description:
            'One-on-one coaching to help you reach your fitness goals.',
        price: 80000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_fitness_1',
          name: 'Peak Performance',
          location: 'San Diego, CA',
          rating: 5.0,
          reviewCount: 120,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['health', 'fitness', 'training'],
        rating: 5.0,
        reviewCount: 55,
      ),
      Product(
        id: 'svc_fit_2',
        title: 'Home Gym Setup Consultation',
        description:
            'Expert advice on equipment selection and layout for your home gym.',
        price: 15000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_fitness_2',
          name: 'Gym Architects',
          location: 'Boulder, CO',
          rating: 4.7,
          reviewCount: 45,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['health', 'fitness', 'design'],
        rating: 4.7,
        reviewCount: 18,
      ),

      // -- General / Other --
      Product(
        id: 'svc_legal_general',
        title: 'General Legal Consultation',
        description: '1-hour consultation for general legal inquiries.',
        price: 25000,
        currencyCode: 'USD',
        variants: [],
        seller: Seller(
          id: 'sell_legal_1',
          name: 'Metro Law Partners',
          location: 'Boston, MA',
          rating: 4.8,
          reviewCount: 150,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1505664194779-8beaceb93744?auto=format&fit=crop&q=80&w=1000',
        ],
        tags: ['legal', 'consulting'],
        rating: 4.8,
        reviewCount: 30,
      ),
      Product(
        id: 'stub_prod_1',
        title: 'Premium Wireless Headphones',
        description:
            'Noise cancelling, 30h battery life, premium sound quality.',
        price: 29999, // cents
        currencyCode: 'USD',
        variants: [
          ProductVariant(id: 'v1', title: 'Black'),
          ProductVariant(id: 'v2', title: 'Silver'),
        ],
        seller: Seller(
          id: 'stub_seller_1',
          name: 'TechGear Pro',
          location: 'San Francisco, CA',
          rating: 4.8,
          reviewCount: 1240,
          isVerified: true,
        ),
        images: [
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?q=80&w=1000&auto=format&fit=crop',
        ],
        tags: ['electronics', 'audio'],
        rating: 4.8,
        reviewCount: 42,
      ),
    ];
  }

  @override
  Future<FulfillmentJourney?> getFulfillmentJourney(String sellerId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Return a dummy journey
    return null;
  }
}

class RemoteMarketplaceService implements MarketplaceService {
  @override
  Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse(
          '${AppConstants.apiBaseUrl}/store/products?fields=+seller.*,variants.*,variants.prices.*,images.*,tags.*,+metadata&limit=500',
        ),
        headers: {'x-publishable-api-key': AppConstants.publishableApiKey},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final productsList = data['products'] as List;
        return productsList.map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<FulfillmentJourney?> getFulfillmentJourney(String sellerId) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${AppConstants.apiBaseUrl}/store/fulfillment-journeys/$sellerId',
        ),
        headers: {'x-publishable-api-key': AppConstants.publishableApiKey},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['journey'] != null) {
          return FulfillmentJourney.fromJson(data['journey']);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
