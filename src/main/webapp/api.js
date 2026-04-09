```javascript
// api.js - Centralized API Utility for Cart.It

const API_BASE_URL = "";

/* Helper function for all API calls */
async function fetchAPI(endpoint, options = {}) {

    try {

        const url = endpoint.startsWith("http")
            ? endpoint
            : API_BASE_URL + endpoint;

        const response = await fetch(url, options);

        if (!response.ok) {
            const errorText = await response.text();
            throw new Error("API HTTP error: " + response.status + " " + errorText);
        }

        return await response.json();

    } catch (error) {
        console.error("API Error on " + endpoint + " :", error);
        throw error;
    }
}

/* Fetch all products */
async function getProducts(category) {

    let url = "/getProducts";

    if (category) {
        url = url + "?category=" + encodeURIComponent(category);
    }

    return await fetchAPI(url);
}

/* Fetch single product */
async function getProduct(id) {

    if (!id) {
        throw new Error("Product ID is required");
    }

    return await fetchAPI("/getProduct?id=" + encodeURIComponent(id));
}

/* Add item to cart */
async function addToCartAPI(productId, userEmail, quantity) {

    if (!quantity) {
        quantity = 1;
    }

    return await fetchAPI("/addToCart", {
        method: "POST",
        headers: {
            "Content-Type": "application/x-www-form-urlencoded"
        },
        body: "productId=" + encodeURIComponent(productId) +
              "&userEmail=" + encodeURIComponent(userEmail) +
              "&quantity=" + encodeURIComponent(quantity)
    });
}

/* Create order */
async function createOrderAPI(orderDetails) {

    return await fetchAPI("/createOrder", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify(orderDetails)
    });
}

/* Login user */
async function loginAPI(email, password) {

    return await fetchAPI("/login", {
        method: "POST",
        headers: {
            "Content-Type": "application/x-www-form-urlencoded"
        },
        body: "email=" + encodeURIComponent(email) +
              "&password=" + encodeURIComponent(password)
    });
}
```
