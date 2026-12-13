package com.cardsdkreactnative

import android.view.LayoutInflater
import android.view.View
import com.facebook.react.bridge.Arguments
import com.facebook.react.bridge.ReactContext
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.bridge.ReadableMap
import com.facebook.react.bridge.WritableMap
import com.facebook.react.common.MapBuilder
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.annotations.ReactProp
import com.facebook.react.uimanager.events.RCTEventEmitter
import company.tap.tapcardformkit.open.TapCardStatusDelegate
import company.tap.tapcardformkit.open.web_wrapper.TapCardConfiguration
import company.tap.tapcardformkit.open.web_wrapper.TapCardKit

class CardSdkReactNativeViewManager : SimpleViewManager<View>() {
  val GENERATE_TOKEN = 3

  override fun getName() = "CardSdkReactNativeView"

  override fun createViewInstance(reactContext: ThemedReactContext): View {
    return LayoutInflater.from(reactContext).inflate(R.layout.cardview, null)
  }

  override fun getCommandsMap(): MutableMap<String, Int>? {
    return MapBuilder.of("generateToken", GENERATE_TOKEN)
  }

  // Each React view holds its own card form, so commands and config go to the view React names,
  // never to the most recently created one.
  private fun cardForm(view: View): TapCardKit? = view.findViewById(R.id.tapCardForm)

  override fun receiveCommand(root: View, commandId: Int, args: ReadableArray?) {
    if (commandId == GENERATE_TOKEN) {
      cardForm(root)?.generateTapToken()
    }
  }

  override fun getExportedCustomDirectEventTypeConstants(): MutableMap<String, Any>? {
    return MapBuilder.builder<String, Any>()
      .put("onHeightChange", MapBuilder.of("registrationName", "onHeightChange"))
      .put("onSuccess", MapBuilder.of("registrationName", "onSuccess"))
      .put("onReadyCallback", MapBuilder.of("registrationName", "onReadyCallback"))
      .put("onFocusCallback", MapBuilder.of("registrationName", "onFocusCallback"))
      .put("onBinIdentification", MapBuilder.of("registrationName", "onBinIdentification"))
      .put("onInvalidInput", MapBuilder.of("registrationName", "onInvalidInput"))
      .put("onError", MapBuilder.of("registrationName", "onError"))
      .put("onChangeSaveCard", MapBuilder.of("registrationName", "onChangeSaveCard"))
      .build()
      .toMutableMap()
  }

  @ReactProp(name = "config")
  fun setConfig(view: View, config: ReadableMap) {
    val cardForm = cardForm(view) ?: return
    val configMap = HashMap<String, Any>()
    for ((key, value) in config.toHashMap()) {
      if (value != null) configMap[key] = value
    }

    fun send(eventName: String, event: WritableMap) {
      (view.context as? ReactContext)
        ?.getJSModule(RCTEventEmitter::class.java)
        ?.receiveEvent(view.id, eventName, event)
    }
    fun sendString(eventName: String, data: String) =
      send(eventName, Arguments.createMap().apply { putString("data", data) })
    fun sendBoolean(eventName: String, data: Boolean) =
      send(eventName, Arguments.createMap().apply { putBoolean("data", data) })

    TapCardConfiguration.configureWithTapCardDictionaryConfiguration(view.context, cardForm, configMap, object : TapCardStatusDelegate {

      override fun onHeightChange(heightChange: String) {
        // The value comes from the card web page: ignore anything that is not a number.
        val height = heightChange.toDoubleOrNull()?.toInt() ?: return
        send("onHeightChange", Arguments.createMap().apply { putInt("data", height) })
      }

      // isValid is true when the input is invalid (Card-Android's naming).
      override fun onInValidInput(isValid: Boolean) = sendBoolean("onInvalidInput", isValid)

      // Card-Android reports valid input as the string "true"; React Native has one event for
      // both, onInvalidInput, so a valid input is sent as invalid = false.
      override fun onValidInput(isValid: String) = sendBoolean("onInvalidInput", !isValid.toBoolean())

      override fun onBindIdentification(data: String) = sendString("onBinIdentification", data)

      override fun onCardError(error: String) = sendString("onError", error)

      override fun onCardFocus() = sendString("onFocusCallback", "")

      override fun onCardReady() = sendString("onReadyCallback", "")

      override fun onCardSuccess(data: String) = sendString("onSuccess", data)

      override fun onChangeSaveCard(enabled: Boolean) = sendBoolean("onChangeSaveCard", enabled)
    })
  }
}
