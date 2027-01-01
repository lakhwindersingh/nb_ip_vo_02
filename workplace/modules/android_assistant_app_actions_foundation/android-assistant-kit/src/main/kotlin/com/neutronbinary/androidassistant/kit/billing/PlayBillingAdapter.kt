package com.neutronbinary.androidassistant.kit.billing

import android.app.Activity
import android.content.Context
import com.android.billingclient.api.BillingFlowParams
import com.android.billingclient.api.AcknowledgePurchaseParams
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.Purchase
import com.android.billingclient.api.PurchasesUpdatedListener
import com.android.billingclient.api.QueryProductDetailsParams
import com.android.billingclient.api.QueryPurchasesParams
import java.io.Closeable
import kotlin.coroutines.resume
import kotlinx.coroutines.suspendCancellableCoroutine

fun interface PurchaseVerifier {
    suspend fun verify(purchaseToken: String, productIds: Set<String>): PurchaseVerification
}

data class BillingQueryResult<T>(
    val responseCode: Int,
    val value: T?,
)

sealed interface PurchaseAccess {
    class Granted internal constructor(val productIds: Set<String>) : PurchaseAccess
    data object Pending : PurchaseAccess
    data object Denied : PurchaseAccess
}

class PlayBillingAdapter(
    context: Context,
    private val verifier: PurchaseVerifier,
    private val onPurchaseUpdate: (BillingResult, List<Purchase>?) -> Unit = { _, _ -> },
) : PurchasesUpdatedListener, Closeable {
    private val client = BillingClient.newBuilder(context.applicationContext)
        .setListener(this)
        .enablePendingPurchases(
            PendingPurchasesParams.newBuilder()
                .enableOneTimeProducts()
                .enablePrepaidPlans()
                .build(),
        )
        .build()

    suspend fun connect(): Boolean = suspendCancellableCoroutine { continuation ->
        if (client.isReady) {
            continuation.resume(true)
            return@suspendCancellableCoroutine
        }
        client.startConnection(object : BillingClientStateListener {
            override fun onBillingSetupFinished(result: BillingResult) {
                if (continuation.isActive) {
                    continuation.resume(result.responseCode == BillingClient.BillingResponseCode.OK)
                }
            }

            override fun onBillingServiceDisconnected() {
                if (continuation.isActive) continuation.resume(false)
            }
        })
    }

    suspend fun queryProductDetails(productIds: List<String>, productType: String): BillingQueryResult<List<ProductDetails>> {
        require(productIds.isNotEmpty() && productIds.size <= 50)
        require(productIds.all { it.matches(Regex("[A-Za-z0-9._-]{1,200}")) })
        require(productType == BillingClient.ProductType.INAPP || productType == BillingClient.ProductType.SUBS)
        if (!client.isReady) return BillingQueryResult(BillingClient.BillingResponseCode.SERVICE_DISCONNECTED, null)

        val params = QueryProductDetailsParams.newBuilder()
            .setProductList(
                productIds.distinct().map { productId ->
                    QueryProductDetailsParams.Product.newBuilder()
                        .setProductId(productId)
                        .setProductType(productType)
                        .build()
                },
            )
            .build()
        return suspendCancellableCoroutine { continuation ->
            client.queryProductDetailsAsync(params) { result, detailsResult ->
                if (continuation.isActive) {
                    continuation.resume(BillingQueryResult(result.responseCode, detailsResult.productDetailsList))
                }
            }
        }
    }

    suspend fun queryOwnedPurchases(productType: String): BillingQueryResult<List<Purchase>> {
        require(productType == BillingClient.ProductType.INAPP || productType == BillingClient.ProductType.SUBS)
        if (!client.isReady) return BillingQueryResult(BillingClient.BillingResponseCode.SERVICE_DISCONNECTED, null)
        val params = QueryPurchasesParams.newBuilder().setProductType(productType).build()
        return suspendCancellableCoroutine { continuation ->
            client.queryPurchasesAsync(params) { result, purchases ->
                if (continuation.isActive) continuation.resume(BillingQueryResult(result.responseCode, purchases))
            }
        }
    }

    fun launchPurchaseFlow(
        activity: Activity,
        productDetails: ProductDetails,
        offerToken: String? = null,
    ): BillingResult {
        check(client.isReady) { "Billing service is not connected" }
        require(offerToken == null || (offerToken.isNotBlank() && offerToken.length <= 512))
        val detailsParams = BillingFlowParams.ProductDetailsParams.newBuilder()
            .setProductDetails(productDetails)
            .apply { offerToken?.let(::setOfferToken) }
            .build()
        val flowParams = BillingFlowParams.newBuilder()
            .setProductDetailsParamsList(listOf(detailsParams))
            .build()
        return client.launchBillingFlow(activity, flowParams)
    }

    suspend fun entitlementFor(purchase: Purchase): PurchaseAccess {
        if (purchase.purchaseState != Purchase.PurchaseState.PURCHASED) {
            return PurchaseAccess.Pending
        }
        val productIds = purchase.productsList.map { it.productId }.toSet()
        if (productIds.isEmpty()) return PurchaseAccess.Denied
        val verification = try {
            verifier.verify(purchase.purchaseToken, productIds)
        } catch (_: Exception) {
            PurchaseVerification.RETRY_LATER
        }
        return when (PurchaseEntitlementGate.resolve(true, productIds, verification)) {
            PurchaseEntitlement.GRANTED -> PurchaseAccess.Granted(productIds)
            PurchaseEntitlement.PENDING -> PurchaseAccess.Pending
            PurchaseEntitlement.DENIED -> PurchaseAccess.Denied
        }
    }

    suspend fun acknowledgeVerifiedPurchase(purchase: Purchase, access: PurchaseAccess.Granted): Int {
        require(purchase.productsList.map { it.productId }.toSet() == access.productIds)
        if (purchase.isAcknowledged) return BillingClient.BillingResponseCode.OK
        val params = AcknowledgePurchaseParams.newBuilder()
            .setPurchaseToken(purchase.purchaseToken)
            .build()
        return suspendCancellableCoroutine { continuation ->
            client.acknowledgePurchase(params) { result ->
                if (continuation.isActive) continuation.resume(result.responseCode)
            }
        }
    }

    override fun onPurchasesUpdated(result: BillingResult, purchases: MutableList<Purchase>?) {
        onPurchaseUpdate(result, purchases)
    }

    override fun close() {
        client.endConnection()
    }
}