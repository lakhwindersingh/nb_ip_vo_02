package com.neutronbinary.androidassistant.kit.privacy

data class BoundedSharedText(
    val text: String,
    val wasTruncated: Boolean,
)

object SharedTextPolicy {
    const val maximumCharacters = 20_000

    private val emailPattern = Regex("(?i)\\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}\\b")
    private val phonePattern = Regex("(?<!\\w)(?:\\+?\\d[\\d .()/-]{7,}\\d)(?!\\w)")

    fun boundAndRedact(value: CharSequence): BoundedSharedText {
        val source = value.toString()
        val truncated = source.length > maximumCharacters
        val bounded = source.take(maximumCharacters)
        val redacted = phonePattern.replace(emailPattern.replace(bounded) { "[redacted email]" }) {
            "[redacted phone]"
        }
        return BoundedSharedText(redacted, truncated)
    }
}

data class SharedImageDescriptor(
    val byteCount: Long,
    val width: Int,
    val height: Int,
)

sealed interface SharedImageValidation {
    data object Valid : SharedImageValidation
    data object Empty : SharedImageValidation
    data object TooLarge : SharedImageValidation
    data object InvalidDimensions : SharedImageValidation
    data object TooManyPixels : SharedImageValidation
}

object SharedImagePolicy {
    const val maximumBytes = 20L * 1024 * 1024
    const val maximumDimension = 4_096
    const val maximumPixels = 12_000_000L

    fun validate(image: SharedImageDescriptor): SharedImageValidation {
        if (image.byteCount <= 0 || image.width <= 0 || image.height <= 0) {
            return SharedImageValidation.Empty
        }
        if (image.byteCount > maximumBytes) return SharedImageValidation.TooLarge
        if (image.width > maximumDimension || image.height > maximumDimension) {
            return SharedImageValidation.InvalidDimensions
        }
        val pixels = image.width.toLong() * image.height.toLong()
        if (pixels > maximumPixels) return SharedImageValidation.TooManyPixels
        return SharedImageValidation.Valid
    }
}