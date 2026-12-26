local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local RobloxSubscriptionHeadlessListenerHost = require(RobloxSubscriptionPurchaseApp.Components.RobloxSubscriptionHeadlessListenerHost)
local RobloxSubscriptionStore = require(RobloxSubscriptionPurchaseApp.Store.RobloxSubscriptionStore)

local fn

local function close()
	if fn then
		fn()
		fn = nil
	end
end

local function render()
	local robloxSubscriptionStore = RobloxSubscriptionStore.get()
	robloxSubscriptionStore.triggerUnmountUI()

	local folder = Instance.new("Folder")
	folder.Name = "RobloxSubscriptionPurchaseHeadlessOverlay"
	folder.Parent = game:GetService("CoreGui")

	local root = ReactRoblox.createRoot(folder)
	root:render(React.createElement(RobloxSubscriptionHeadlessListenerHost))

	local function cleanup()
		root:unmount()
		folder:Destroy()
	end

	fn = cleanup
	robloxSubscriptionStore.setOnUnmountUI(cleanup)

	return cleanup
end

return {
	render = render,
	close = close,
}