local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Chrome = RobloxGui.Modules.Chrome

local React = require(CorePackages.Packages.React)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local useObservableValue = require(Chrome.ChromeShared.Hooks.useObservableValue)
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local GamepadConnector =
	if FFlagEnableConsoleExpControls and enabled then require(script.Parent.Parent.GamepadConnector) else nil

local observableValue = require(Chrome.ChromeShared.Service.ChromeUtils).ObservableValue.new(true)

local InExperienceShop = require(CorePackages.Workspace.Packages.InExperienceShop)
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop

local v = InExperienceShop.FFlagEnableExperienceShopGlobalIcon and FFlagEnableInExperienceShop and enabled

local FFlagCenterInExperienceShopWindow = InExperienceShop.FFlagCenterInExperienceShopWindow
local FFlagExperienceShopNewIconography = InExperienceShop.FFlagExperienceShopNewIconography
local ShopGlobalIcon = InExperienceShop.ShopGlobalIcon

local CommonIcon = if v then require(Chrome.Integrations.CommonIcon) else nil

local Service = if v then require(Chrome.Service) else nil

local Constants = if v then require(Chrome.ChromeShared.Unibar.Constants) else nil

local useMappedSignal = if v then require(CorePackages.Workspace.Packages.Chrome).Hooks.useMappedSignal else nil

local mappedSignal = if v and Service and Constants
	then require(Chrome.ChromeShared.Service.ChromeUtils).MappedSignal.new(
		Service:onIntegrationStatusChanged(),
		function()
			return Service:isWindowOpen(Constants.IN_EXPERIENCE_SHOP_ID)
		end
	)
	else nil

local toggleInExperienceShopWindow =
	if v then require(Chrome.Integrations.InExperienceShop.ShopWindowLayout).toggleInExperienceShopWindow else nil

local function getShopGlobalIconEnabled(p)
	if not v then
		return false
	end
	local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
	return if getShopGlobalIconStore then getShopGlobalIconStore(p).getEnabled(p) else false
end

local function getShopGlobalStatusIndicatorEnabled(p)
	if not v then
		return false
	end
	local getShopGlobalIconStore = InExperienceShop.GetShopGlobalIconStore
	return if getShopGlobalIconStore then getShopGlobalIconStore(p).getStatusIndicatorEnabled(p) else false
end

local function handleShopGlobalIconActivated()
	if not v then
		return
	end
	if FFlagCenterInExperienceShopWindow then
		if toggleInExperienceShopWindow then
			toggleInExperienceShopWindow()
		end
	elseif Service and Constants then
		Service:toggleWindow(Constants.IN_EXPERIENCE_SHOP_ID)
	end
end

local function ShopIcon(props)
	local signalState = SignalsReact.useSignalState(getShopGlobalIconEnabled)
	local showStatusIndicator = SignalsReact.useSignalState(getShopGlobalStatusIndicatorEnabled)

	React.useEffect(function()
		if not v then
			return
		end
		return InExperienceShop.initShopGlobalIcon and InExperienceShop.initShopGlobalIcon() or function() end
	end, {})

	local fn = useMappedSignal or function()
		return nil
	end
	local isActive = fn(if signalState then mappedSignal else nil)

	local observableValue2 = useObservableValue(if GamepadConnector == nil then observableValue else GamepadConnector:getShowTopBar())

	if not v or not signalState or not ShopGlobalIcon then
		return nil
	end

	return React.createElement("Frame", {
		Size = UDim2.fromOffset(0, props.buttonSize),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		Icon = React.createElement(ShopGlobalIcon, {
			buttonSize = props.buttonSize,
			leftGap = props.leftGap,
			hidden = observableValue2 == false,
			showStatusIndicator = showStatusIndicator,
			onActivated = handleShopGlobalIconActivated,
			onAreaChanged = props.onAreaChanged,
			isActive = isActive,
			icon = if not FFlagExperienceShopNewIconography and CommonIcon and mappedSignal
				then CommonIcon("BuildingStore", nil, mappedSignal)
				else nil,
		}),
	})
end

return ShopIcon