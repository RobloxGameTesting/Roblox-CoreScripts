local bindableEvent = Instance.new("BindableEvent")

local function firePurchaseCompleted()
	bindableEvent:Fire()
end

return {
	purchaseCompletedEvent = bindableEvent.Event,
	firePurchaseCompleted = firePurchaseCompleted,
}