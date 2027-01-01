package com.neutronbinary.androidassistant.kit.billing

enum class PurchaseVerification {
    VERIFIED,
    RETRY_LATER,
    REJECTED,
    NOT_CONFIGURED,
}

enum class PurchaseEntitlement {
    GRANTED,
    PENDING,
    DENIED,
}

object PurchaseEntitlementGate {
    fun resolve(
        purchaseIsComplete: Boolean,
        productIds: Set<String>,
        verification: PurchaseVerification,
    ): PurchaseEntitlement {
        if (!purchaseIsComplete) return PurchaseEntitlement.PENDING
        if (productIds.isEmpty()) return PurchaseEntitlement.DENIED
        return when (verification) {
            PurchaseVerification.VERIFIED -> PurchaseEntitlement.GRANTED
            PurchaseVerification.RETRY_LATER,
            PurchaseVerification.NOT_CONFIGURED -> PurchaseEntitlement.PENDING
            PurchaseVerification.REJECTED -> PurchaseEntitlement.DENIED
        }
    }
}