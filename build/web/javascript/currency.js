/**
 * Utility functions for Vietnamese currency formatting
 */

/**
 * Format a number to Vietnamese currency format with dot separators
 * @param {number} amount - The amount to format
 * @param {boolean} showSymbol - Whether to show the ₫ symbol (default: true)
 * @returns {string} Formatted currency string
 */
function formatVietnameseCurrency(amount, showSymbol = true) {
    try {
        // Convert to long to avoid decimal issues
        const longAmount = Math.round(amount);
        
        // Format according to Vietnamese standard: 1.234.567 ₫
        const numberStr = longAmount.toString();
        
        // Add dot separators for thousands from right to left
        let formatted = '';
        for (let i = numberStr.length - 1; i >= 0; i--) {
            if (i < numberStr.length - 1 && (numberStr.length - 1 - i) % 3 === 0) {
                formatted = '.' + formatted;
            }
            formatted = numberStr[i] + formatted;
        }
        
        return formatted + (showSymbol ? ' ₫' : '');
    } catch (error) {
        // Fallback if there's an error
        return longAmount.toString() + (showSymbol ? ' ₫' : '');
    }
}

/**
 * Format a number to Vietnamese number format (without currency symbol)
 * @param {number} number - The number to format
 * @returns {string} Formatted number string
 */
function formatVietnameseNumber(number) {
    try {
        // Convert to long to avoid decimal issues
        const longNumber = Math.round(number);
        
        // Format according to Vietnamese standard: 1.234.567
        const numberStr = longNumber.toString();
        
        // Add dot separators for thousands from right to left
        let formatted = '';
        for (let i = numberStr.length - 1; i >= 0; i--) {
            if (i < numberStr.length - 1 && (numberStr.length - 1 - i) % 3 === 0) {
                formatted = '.' + formatted;
            }
            formatted = numberStr[i] + formatted;
        }
        
        return formatted;
    } catch (error) {
        // Fallback if there's an error
        return Math.round(number).toString();
    }
}

/**
 * Parse a Vietnamese formatted currency string back to number
 * @param {string} formattedString - The formatted currency string
 * @returns {number} The parsed number
 */
function parseVietnameseCurrency(formattedString) {
    try {
        // Remove currency symbol and dots, then parse
        const cleanString = formattedString.replace(/[₫\s.]/g, '');
        return parseInt(cleanString) || 0;
    } catch (error) {
        return 0;
    }
}

/**
 * Format input field for Vietnamese currency
 * @param {HTMLInputElement} input - The input element to format
 */
function formatPriceInput(input) {
    let value = input.value.replace(/[^\d]/g, '');
    if (value) {
        value = parseInt(value);
        // Format according to Vietnamese standard: 150.000 ₫
        input.value = formatVietnameseNumber(value) + ' ₫';
    }
}

/**
 * Parse price from input field
 * @param {HTMLInputElement} input - The input element to parse
 * @returns {number} The parsed price value
 */
function parsePriceInput(input) {
    let value = input.value.replace(/[^\d]/g, '');
    return value ? parseInt(value) : 0;
}

/**
 * Initialize currency formatting for all price inputs
 */
function initializeCurrencyFormatting() {
    const priceInputs = document.querySelectorAll('input[name="price"], input[data-currency="vnd"]');
    priceInputs.forEach(input => {
        input.addEventListener('input', function() {
            formatPriceInput(this);
        });
        
        input.addEventListener('blur', function() {
            const value = parsePriceInput(this);
            if (value > 0) {
                this.value = formatVietnameseNumber(value) + ' ₫';
            }
        });
        
        input.addEventListener('focus', function() {
            const value = parsePriceInput(this);
            if (value > 0) {
                this.value = value.toString();
            }
        });
    });
}

// Auto-initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', function() {
    initializeCurrencyFormatting();
});

// Export functions for use in other scripts
if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
        formatVietnameseCurrency,
        formatVietnameseNumber,
        parseVietnameseCurrency,
        formatPriceInput,
        parsePriceInput,
        initializeCurrencyFormatting
    };
} 