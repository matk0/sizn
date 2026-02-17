# Mitochondriac Testing Checklist

This document provides a comprehensive testing checklist for manually testing all features in the Mitochondriac application. Check off items as you complete testing to track your progress.

## 🧪 Test Environment Setup

### Prerequisites
- [ ] **Database**: Ensure database is seeded with test data (`rails db:seed`)
- [ ] **Test Users**: Create test accounts or use existing ones
  - [ ] Regular user (for buyer testing)
  - [ ] Seller user (for store management testing)
- [ ] **Test Data**: Ensure foods are available in the database (63 Slovak foods)

## 🍎 Core Food Management Features

### Food Discovery & Browsing
- [ ] **Browse seasonal foods**
  - [ ] Navigate to the homepage (`/`)
  - [ ] Click "Preskúmajte potraviny" (Explore Foods)
  - [ ] **Verify**: Food list displays with seasonal filtering
  - [ ] **Verify**: Foods show harvest months, storage info, images
  - [ ] **Verify**: Foods are categorized as fruits/vegetables

- [ ] **Food detail pages**
  - [ ] Click on any food item from the food list
  - [ ] **Verify**: Food detail page loads with comprehensive information
  - [ ] **Verify**: Harvest months and storage months are displayed
  - [ ] **Verify**: Nutrition information is visible
  - [ ] **Verify**: Interest counts are shown ("X ľudí má záujem")

### Interest System Testing
- [ ] **Express buying interest (authenticated)**
  - [ ] On a food detail page, click "Chcem Kúpiť" (I want to buy)
  - [ ] Fill in the interest form with description
  - [ ] Submit the form
  - [ ] **Verify**: Interest is created and shows in dashboard
  - [ ] **Verify**: Interest appears in food's buyer list

- [ ] **Express selling interest (authenticated)**
  - [ ] On a food detail page, click "Chcem Predať" (I want to sell)
  - [ ] Fill in the interest form with description
  - [ ] Submit the form
  - [ ] **Verify**: Interest is created and shows in dashboard
  - [ ] **Verify**: Interest appears in food's seller list

## 👤 User Authentication & Profile Features

### User Registration
- [ ] **New user registration**
  - [ ] Navigate to registration page (`/users/sign_up`)
  - [ ] Fill in required fields (email, password, GDPR consent)
  - [ ] Submit registration form
  - [ ] **Verify**: Account is created successfully
  - [ ] **Verify**: User is redirected to dashboard
  - [ ] **Verify**: GDPR consent is recorded

### User Login/Logout
- [ ] **User authentication**
  - [ ] Navigate to login page (`/users/sign_in`)
  - [ ] Enter valid credentials
  - [ ] **Verify**: Login successful, redirected to dashboard
  - [ ] Click logout
  - [ ] **Verify**: User is logged out and redirected

### Profile Management
- [ ] **Profile editing**
  - [ ] Navigate to profile page (`/users/edit`)
  - [ ] Update profile information (name, phone, location)
  - [ ] **Verify**: Google Places API autocomplete works for address
  - [ ] **Verify**: Profile updates are saved
  - [ ] **Verify**: Travel radius can be set (default 20km)

## 🏪 Seller System Features

### Store Creation & Onboarding
- [ ] **First-time seller onboarding**
  - [ ] Login as user without a store
  - [ ] Navigate to dashboard (`/dashboard`)
  - [ ] **Verify**: "Začať predávať" (Start Selling) button is visible
  - [ ] Click "Začať predávať"
  - [ ] Fill in store creation form:
    - [ ] Store name (required)
    - [ ] Description (optional)
    - [ ] Phone number (required)
    - [ ] Address with Google Places autocomplete (required)
  - [ ] Upload store profile picture (optional)
  - [ ] Submit form
  - [ ] **Verify**: Store is created successfully
  - [ ] **Verify**: User is redirected to store management page
  - [ ] **Verify**: Dashboard now shows seller sections

### Store Management
- [ ] **Edit existing store**
  - [ ] Login as user with a store
  - [ ] Navigate to dashboard
  - [ ] Click "Upraviť predajňu" (Edit Store)
  - [ ] Update store information
  - [ ] **Verify**: Changes are saved
  - [ ] **Verify**: Google Places API works for address updates

- [ ] **Store activation/deactivation**
  - [ ] In store edit form, toggle "Predajňa je aktívna" checkbox
  - [ ] Save changes
  - [ ] **Verify**: Store status updates correctly
  - [ ] **Verify**: Inactive stores are hidden from public view
  - [ ] **Verify**: Marketplace only shows items from active stores

### Store Item Management
- [ ] **Add new store items**
  - [ ] Navigate to store items page (`/stores/:id/store_items`)
  - [ ] Click "Pridať položku" (Add Item)
  - [ ] Fill in item details:
    - [ ] Select food from dropdown
    - [ ] Enter quantity (decimal allowed)
    - [ ] Enter unit price
    - [ ] Select price unit (per 100g or per 1kg)
    - [ ] Set availability status
  - [ ] Submit form
  - [ ] **Verify**: Item is added to store
  - [ ] **Verify**: Item appears in store's public page
  - [ ] **Verify**: Item appears in store's public page

- [ ] **Edit store items**
  - [ ] From store items list, click "Upraviť" (Edit) on any item
  - [ ] Modify item details (quantity, price, availability)
  - [ ] Save changes
  - [ ] **Verify**: Changes are reflected in store
  - [ ] **Verify**: Public pages update accordingly

- [ ] **Delete store items**
  - [ ] From store items list, click "Odstrániť" (Delete) on any item
  - [ ] Confirm deletion
  - [ ] **Verify**: Item is removed from store
  - [ ] **Verify**: Item no longer appears in public views

### Store Item Validation Testing
- [ ] **Form validation**
  - [ ] Try to create store item with missing required fields
  - [ ] **Verify**: Appropriate error messages display
  - [ ] Try to enter negative quantities or prices
  - [ ] **Verify**: Validation prevents submission
  - [ ] Try to add duplicate food items to same store
  - [ ] **Verify**: Uniqueness validation works

## 🌍 Public Store Features

### Public Store Pages
- [ ] **View public store (no authentication required)**
  - [ ] Navigate to any store URL (`/stores/:id`)
  - [ ] **Verify**: Store information displays correctly:
    - [ ] Store name and description
    - [ ] Contact information (phone, address)
    - [ ] Profile picture (if uploaded)
    - [ ] Store activation status
  - [ ] **Verify**: Available items are displayed with:
    - [ ] Food images and names
    - [ ] Quantities and pricing
    - [ ] Price units (per 100g/1kg)
  - [ ] **Verify**: Unavailable items are not shown
  - [ ] **Verify**: Contact information is accessible

- [ ] **Store not found handling**
  - [ ] Navigate to non-existent store URL (`/stores/99999`)
  - [ ] **Verify**: Appropriate error message or 404 page

- [ ] **Inactive store handling**
  - [ ] Navigate to inactive store URL
  - [ ] **Verify**: Store is either hidden or shows inactive status

## 🔧 Dashboard Features

### Buyer Dashboard
- [ ] **Regular user dashboard**
  - [ ] Login as user without a store
  - [ ] Navigate to dashboard
  - [ ] **Verify**: Shows sections for:
    - [ ] Buy interests ("Moje nákupné záujmy")
    - [ ] Sell interests ("Moje predajné záujmy")
    - [ ] Matches ("Vaše zhody")
    - [ ] Store creation prompt ("Začať predávať")

### Seller Dashboard
- [ ] **Seller user dashboard**
  - [ ] Login as user with a store
  - [ ] Navigate to dashboard
  - [ ] **Verify**: Shows sections for:
    - [ ] Interest management
    - [ ] Store management ("Moja predajňa")
    - [ ] Store statistics
    - [ ] Quick links to store items

- [ ] **Store statistics**
  - [ ] In seller dashboard, check store statistics section
  - [ ] **Verify**: Shows correct counts for:
    - [ ] Total items in store
    - [ ] Available items
    - [ ] Store status (active/inactive)

## 🔒 Authentication & Authorization

### Access Control Testing
- [ ] **Unauthenticated access**
  - [ ] Logout from application
  - [ ] Try to access protected pages:
    - [ ] Dashboard (`/dashboard`)
    - [ ] Store creation (`/stores/new`)
    - [ ] Store editing
  - [ ] **Verify**: Redirected to login page

- [ ] **Store ownership validation**
  - [ ] Login as User A with a store
  - [ ] Try to access User B's store edit page
  - [ ] **Verify**: Access denied or redirected
  - [ ] **Verify**: Can only edit own store

- [ ] **Store item ownership**
  - [ ] Login as User A
  - [ ] Try to add/edit items to User B's store
  - [ ] **Verify**: Access denied
  - [ ] **Verify**: Can only manage own store's items

## 📱 Responsive Design Testing

### Mobile Compatibility
- [ ] **Mobile interface**
  - [ ] Access application on mobile device or use browser dev tools
  - [ ] Test all major features:
    - [ ] Food browsing
    - [ ] Store pages
    - [ ] Dashboard
    - [ ] Forms and inputs
  - [ ] **Verify**: Layout adapts properly to mobile screens
  - [ ] **Verify**: Forms are usable on mobile
  - [ ] **Verify**: Navigation works correctly

### Desktop Experience
- [ ] **Desktop interface**
  - [ ] Access application on desktop browser
  - [ ] **Verify**: Takes advantage of larger screen space
  - [ ] **Verify**: Multi-column layouts where appropriate
  - [ ] **Verify**: Hover states and interactions work

## 🌐 Google Services Integration

### Google Places API
- [ ] **Address autocomplete**
  - [ ] In store creation/editing form, start typing address
  - [ ] **Verify**: Google Places suggestions appear
  - [ ] Select a suggestion
  - [ ] **Verify**: Full address is populated
  - [ ] **Verify**: Latitude/longitude are captured

- [ ] **Places API fallback**
  - [ ] Test in environment where Google Places might be blocked
  - [ ] **Verify**: Form still allows manual address entry
  - [ ] **Verify**: Application doesn't break without Places API

## 🧪 Error Handling & Edge Cases

### Error Scenarios
- [ ] **Network issues**
  - [ ] Disconnect internet during form submission
  - [ ] **Verify**: Appropriate error messages display
  - [ ] **Verify**: Form data is preserved when possible

- [ ] **Invalid data submission**
  - [ ] Submit forms with invalid data (SQL injection attempts, XSS)
  - [ ] **Verify**: Input is properly sanitized
  - [ ] **Verify**: No security vulnerabilities

- [ ] **File upload errors**
  - [ ] Try uploading invalid file types for store profile pictures
  - [ ] Try uploading very large files
  - [ ] **Verify**: Appropriate validation and error messages

## 🔍 Search & Discovery Features

### Food Search
- [ ] **Food search functionality**
  - [ ] Use search features on food listing pages
  - [ ] **Verify**: Can search by food name
  - [ ] **Verify**: Search works with Slovak language
  - [ ] **Verify**: Results are relevant and accurate

### Store Discovery
- [ ] **Finding stores**
  - [ ] Use marketplace to discover stores
  - [ ] **Verify**: Can find stores by location
  - [ ] **Verify**: Can find stores by available foods
  - [ ] **Verify**: Search results are accurate

## 📊 Data Integrity Testing

### Data Validation
- [ ] **Store data consistency**
  - [ ] Create store with items
  - [ ] Deactivate store
  - [ ] **Verify**: Items disappear from marketplace
  - [ ] Reactivate store
  - [ ] **Verify**: Items reappear in marketplace

- [ ] **Interest vs store integration**
  - [ ] Create sell interest for a food
  - [ ] Create store with same food item
  - [ ] **Verify**: Both systems work independently
  - [ ] **Verify**: Data remains consistent

## 🔐 Privacy & GDPR Testing

### GDPR Compliance
- [ ] **Data consent**
  - [ ] Register new account
  - [ ] **Verify**: GDPR consent is required
  - [ ] **Verify**: Marketing consent is optional
  - [ ] **Verify**: Consent preferences are saved

- [ ] **Data deletion**
  - [ ] In profile settings, look for GDPR options
  - [ ] **Verify**: Can request data deletion
  - [ ] **Verify**: Account anonymization works
  - [ ] **Verify**: Store data is properly handled during deletion

## 📈 Performance Testing

### Page Load Testing
- [ ] **Page performance**
  - [ ] Navigate to pages with lots of data:
    - [ ] Marketplace with many items
    - [ ] Stores with many products
    - [ ] Dashboard with many interests
  - [ ] **Verify**: Pages load within reasonable time
  - [ ] **Verify**: Images load properly
  - [ ] **Verify**: No broken links or missing resources

---

## 🎯 Key Testing Priorities

### Critical Path Testing
- [ ] **Store Creation Flow**: User registration → store creation → item addition → public visibility
- [ ] **Marketplace Discovery**: Browse marketplace → visit store → view items → contact information
- [ ] **Interest Management**: Express interest → view in dashboard → contact matching

### User Experience Testing
- [ ] **Slovak Language**: All text displays properly in Slovak
- [ ] **Form Usability**: All forms are intuitive and provide clear feedback
- [ ] **Navigation**: Easy to navigate between features
- [ ] **Error Recovery**: Users can recover from errors gracefully

### Data Security Testing
- [ ] **Authentication**: Users can only access their own data
- [ ] **Input Validation**: All user inputs are properly validated
- [ ] **XSS Prevention**: No cross-site scripting vulnerabilities
- [ ] **SQL Injection**: Database queries are properly parameterized

---

## 📝 Testing Progress Summary

### Core Features
- [ ] Food browsing and detail pages
- [ ] Interest creation (buy/sell)
- [ ] User registration and authentication
- [ ] Profile management with Google Places

### Seller System
- [ ] Store creation and onboarding
- [ ] Store item management (CRUD operations)
- [ ] Public store pages
- [ ] Public store pages

### System Features
- [ ] Dashboard features (buyer/seller)
- [ ] Authentication and authorization
- [ ] Mobile and desktop responsiveness
- [ ] Google Services integration

### Quality Assurance
- [ ] Error handling and edge cases
- [ ] Search and discovery features
- [ ] Data integrity and consistency
- [ ] GDPR compliance features
- [ ] Performance and page loads

---

**Testing Progress**: ___/17 major feature areas completed

This comprehensive testing checklist covers all implemented features and ensures the seller system works correctly across all user scenarios and edge cases. Check off each item as you complete testing to track your progress.