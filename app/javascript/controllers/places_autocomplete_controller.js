import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "latitude", "longitude", "address"]
  static values = { 
    apiKey: String,
    country: { type: String, default: "sk" },
    language: { type: String, default: "sk" },
    useNewApi: { type: Boolean, default: true }, // Flag to control which API to use
    placeTypes: { type: Array, default: ['locality', 'sublocality', 'administrative_area_level_3'] } // Types of places to search for
  }

  connect() {
    if (this.apiKeyValue) {
      this.loadGoogleMapsScript()
    } else {
      console.warn("Google Places API key not provided")
    }
  }

  loadGoogleMapsScript() {
    if (window.google && window.google.maps) {
      this.initializeAutocomplete()
      return
    }

    // Check if script is already loading
    if (window.googleMapsLoading) {
      // Script is already loading, wait for it
      window.googleMapsLoading.then(() => this.initializeAutocomplete())
      return
    }

    // Check if script already exists
    const existingScript = document.querySelector('script[src*="maps.googleapis.com"]')
    if (existingScript) {
      // Script exists but may not be loaded yet
      if (window.google && window.google.maps) {
        this.initializeAutocomplete()
      } else {
        existingScript.addEventListener('load', () => this.initializeAutocomplete())
      }
      return
    }

    // Create promise to track loading
    window.googleMapsLoading = new Promise((resolve, reject) => {
      const script = document.createElement('script')
      // Load the beta channel to ensure PlaceAutocompleteElement is available
      script.src = `https://maps.googleapis.com/maps/api/js?key=${this.apiKeyValue}&libraries=places&language=${this.languageValue}&v=beta`
      script.async = true
      script.defer = true
      script.onload = () => {
        delete window.googleMapsLoading
        resolve()
        this.initializeAutocomplete()
      }
      script.onerror = () => {
        delete window.googleMapsLoading
        reject(new Error("Failed to load Google Maps script"))
        console.error("Failed to load Google Maps script")
      }
      
      document.head.appendChild(script)
    })
  }

  initializeAutocomplete() {
    if (!this.hasInputTarget) return

    // Check if we should use the new API and if it's available
    if (this.useNewApiValue && window.google?.maps?.places?.PlaceAutocompleteElement) {
      this.initializeNewAutocomplete()
    } else {
      // Fallback to legacy API
      this.initializeLegacyAutocomplete()
    }
  }

  initializeNewAutocomplete() {
    try {
      // Ensure we don't initialize twice
      if (this.placeAutocomplete) {
        return
      }

      // Create PlaceAutocompleteElement with proper options
      const options = {
        componentRestrictions: { country: [this.countryValue] },
        types: this.placeTypesValue, // Use configurable place types
        requestedLanguage: this.languageValue,
        requestedRegion: this.countryValue
      }

      this.placeAutocomplete = new google.maps.places.PlaceAutocompleteElement(options)
      
      // Replace the input element with the PlaceAutocompleteElement
      this.inputTarget.style.display = 'none'
      this.inputTarget.parentNode.insertBefore(this.placeAutocomplete, this.inputTarget.nextSibling)
      
      // Apply the same CSS classes to the new element
      this.placeAutocomplete.classList.add(...this.inputTarget.classList)
      
      // Set placeholder and initial value if the inner input exists
      const placeholder = this.inputTarget.getAttribute('placeholder')
      const initialValue = this.inputTarget.value
      
      // Wait for the element to be fully rendered
      setTimeout(() => {
        const innerInput = this.placeAutocomplete.querySelector('input')
        if (innerInput) {
          if (placeholder) {
            innerInput.setAttribute('placeholder', placeholder)
          }
          // Set initial value from the original input
          if (initialValue) {
            innerInput.value = initialValue
          }
        }
      }, 100)

      // Handle place selection with correct event structure
      this.placeAutocomplete.addEventListener('gmp-placeselect', async (event) => {
        await this.handleNewPlaceSelect(event)
      })

      // Sync the value from PlaceAutocompleteElement to the hidden original input
      // This handles cases where user types manually without selecting from dropdown
      const syncValue = () => {
        const innerInput = this.placeAutocomplete.querySelector('input')
        if (innerInput && this.hasInputTarget) {
          console.log('Syncing value from autocomplete to original input:', innerInput.value)
          this.inputTarget.value = innerInput.value
        }
      }

      // Listen for input changes in the PlaceAutocompleteElement
      setTimeout(() => {
        const innerInput = this.placeAutocomplete.querySelector('input')
        if (innerInput) {
          innerInput.addEventListener('input', syncValue)
          innerInput.addEventListener('change', syncValue)
          innerInput.addEventListener('blur', syncValue)
          
          // Also sync on form submission
          const form = this.inputTarget.closest('form')
          if (form) {
            form.addEventListener('submit', () => {
              console.log('Form submitting - final sync')
              syncValue()
              console.log('Original input value before submit:', this.inputTarget.value)
            })
          }
        }
      }, 100)

      console.log("Using new PlaceAutocompleteElement API")
    } catch (error) {
      console.warn("Failed to initialize PlaceAutocompleteElement, falling back to legacy API:", error)
      this.initializeLegacyAutocomplete()
    }
  }

  async handleNewPlaceSelect(event) {
    try {
      // Get the place from the event
      const place = event.place
      
      if (!place) {
        console.warn("No place data in selection event")
        return
      }
      
      // Fetch additional fields including location
      await place.fetchFields({ 
        fields: ['location', 'displayName', 'formattedAddress', 'addressComponents'] 
      })

      // Update the original input with the display name
      if (this.hasInputTarget) {
        this.inputTarget.value = place.displayName || place.formattedAddress || ''
      }

      // Set coordinates
      if (place.location) {
        if (this.hasLatitudeTarget) {
          this.latitudeTarget.value = place.location.lat()
        }
        
        if (this.hasLongitudeTarget) {
          this.longitudeTarget.value = place.location.lng()
        }
      }

      // Set formatted address - use displayName for consistency with the input
      if (this.hasAddressTarget) {
        this.addressTarget.value = place.displayName || place.formattedAddress || ''
      }

      // Dispatch custom event for any additional handling
      this.dispatch('placeSelected', {
        detail: {
          place: place,
          latitude: place.location?.lat(),
          longitude: place.location?.lng(),
          address: place.displayName || place.formattedAddress || ''
        }
      })
    } catch (error) {
      console.error("Error handling place selection:", error)
    }
  }

  initializeLegacyAutocomplete() {
    // Ensure we don't initialize twice
    if (this.autocomplete) {
      return
    }

    const options = {
      componentRestrictions: { country: this.countryValue },
      fields: ['address_components', 'geometry', 'formatted_address'],
      types: this.placeTypesValue.length > 0 ? this.placeTypesValue : ['(cities)'] // Use configurable place types
    }

    this.autocomplete = new google.maps.places.Autocomplete(this.inputTarget, options)
    this.autocomplete.addListener('place_changed', () => this.placeChanged())
    
    console.log("Using legacy Autocomplete API")
  }

  placeChanged() {
    const place = this.autocomplete.getPlace()

    if (!place.geometry) {
      console.warn("No geometry available for the selected place")
      return
    }

    // Set coordinates
    if (this.hasLatitudeTarget) {
      this.latitudeTarget.value = place.geometry.location.lat()
    }
    
    if (this.hasLongitudeTarget) {
      this.longitudeTarget.value = place.geometry.location.lng()
    }

    // Set formatted address
    if (this.hasAddressTarget) {
      this.addressTarget.value = place.formatted_address
    }

    // Dispatch custom event for any additional handling
    this.dispatch('placeSelected', {
      detail: {
        place: place,
        latitude: place.geometry.location.lat(),
        longitude: place.geometry.location.lng(),
        address: place.formatted_address
      }
    })
  }

  // Method to clear the form
  clear() {
    if (this.hasInputTarget) this.inputTarget.value = ''
    if (this.hasLatitudeTarget) this.latitudeTarget.value = ''
    if (this.hasLongitudeTarget) this.longitudeTarget.value = ''
    if (this.hasAddressTarget) this.addressTarget.value = ''
    
    // Clear the PlaceAutocompleteElement if using new API
    if (this.placeAutocomplete) {
      this.placeAutocomplete.value = ''
    }
  }

  disconnect() {
    if (this.autocomplete) {
      google.maps.event.clearInstanceListeners(this.autocomplete)
    }
    
    // Remove PlaceAutocompleteElement if it exists
    if (this.placeAutocomplete) {
      this.placeAutocomplete.remove()
      if (this.hasInputTarget) {
        this.inputTarget.style.display = ''
      }
    }
  }
}