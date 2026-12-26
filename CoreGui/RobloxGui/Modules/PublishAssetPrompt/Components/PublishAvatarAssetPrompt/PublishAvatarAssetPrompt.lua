local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local React = require(CorePackages.Packages.React)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local mutedError = require(CorePackages.Workspace.Packages.Loggers).mutedError

local Package = script.Parent.Parent
local BasePublishPrompt = require(Package.BasePublishPrompt)
local ObjectViewport = require(Package.Common.ObjectViewport)
local LabeledTextBox = require(Package.Common.LabeledTextBox)
local PublishInfoList = require(Package.Common.PublishInfoList)
local PurchasePrompt = require(CorePackages.Workspace.Packages.PurchasePrompt)
local PublishAssetAnalytics = PurchasePrompt.PublishAssetAnalytics

local parent = Package.Parent

local actions = parent.Actions
local SetPromptVisibility = require(actions.SetPromptVisibility)
local FFlagUseSignalsForPublishAssetPrompt = require(parent.Flags.FFlagUseSignalsForPublishAssetPrompt)

local GetIECPublishPromptStore =
	if FFlagUseSignalsForPublishAssetPrompt then require(parent.Stores.GetIECPublishPromptStore) else nil

local useSignalState = require(CorePackages.Packages.SignalsReact).useSignalState

local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local Constants = require(parent.Constants)
local MakeupPreviewUtils = require(parent.MakeupPreviewUtils)
local MakeupPartGrid = require(Package.Common.MakeupPartGrid)

local udim = UDim.new(0, 20)

local function PublishAvatarAssetPrompt(props)
	local localPlayer = Players.LocalPlayer
	assert(localPlayer, "LocalPlayer must not be nil")

	local v
	local dispatch
	if FFlagUseSignalsForPublishAssetPrompt then
		local iecPublishPromptStore = GetIECPublishPromptStore(false)
		v = {
			accessoryType = useSignalState(iecPublishPromptStore.getAccessoryType),

			accessoryInstance = useSignalState(iecPublishPromptStore.getAccessoryInstance),

			guid = useSignalState(iecPublishPromptStore.getGuid),

			priceInRobux = useSignalState(iecPublishPromptStore.getPriceInRobux),
		}
	else
		v = useSelector(function(p)
			return p.promptRequest.promptInfo
		end)
		dispatch = useDispatch()
	end

	local entry = Constants.AvatarAssetTypeDefaultName[v.accessoryType]
	local text = localPlayer.Name .. "'s " .. entry

	local showingPreviewView, setShowingPreviewView = React.useState(false)
	local state, setState = React.useState(text)
	local state2, setState2 = React.useState(true)
	local state3, setState3 = React.useState(text)
	local state4, setState4 = React.useState(true)
	local showTopScrim, setShowTopScrim = React.useState(false)
	local state5, setState5 = React.useState(true)

	local makeupAssetType = MakeupPreviewUtils.isMakeupAssetType(v.accessoryType)
	local state6, setState6 = React.useState(nil)

	React.useEffect(function()
		if not makeupAssetType or not v.accessoryInstance then
			return function() end
		end

		local makeupHeadPreview = MakeupPreviewUtils.createMakeupHeadPreview(v.accessoryInstance, v.accessoryType)
		setState6(makeupHeadPreview)

		return function()
			if makeupHeadPreview then
				makeupHeadPreview:Destroy()
			end
		end
	end, { v.accessoryInstance, makeupAssetType, v.accessoryType })

	local v2 = if makeupAssetType then state6 else v.accessoryInstance

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)

	local openPreviewView = React.useCallback(function()
		PublishAssetAnalytics.sendButtonClicked(
			PublishAssetAnalytics.Section.BuyCreationPage,
			PublishAssetAnalytics.Element.Expand
		)
		setShowingPreviewView(true)
	end, {})

	local closePreviewView = React.useCallback(function()
		setShowingPreviewView(false)
	end, {})

	local canSubmit = React.useCallback(function()
		return state2 and state4 and v.accessoryInstance ~= nil and state5
	end, { state2, state4, v.accessoryInstance, state5 })

	local onSubmit = React.useCallback(
		function()
			PublishAssetAnalytics.sendButtonClicked(
				PublishAssetAnalytics.Section.BuyCreationPage,
				PublishAssetAnalytics.Element.Buy
			)

			local states = {
				name = state,
				description = state3,
			}

			if PurchasePrompt.initiateAvatarCreationFeePurchase then
				PurchasePrompt.initiateAvatarCreationFeePurchase(
					states,
					v.guid,
					v2,
					v.priceInRobux
				)
			else
				mutedError("PurchasePrompt.initiateAvatarCreationFeePurchase is not available")
			end
		end,
		{ state, state3, v.guid, v.accessoryInstance, v.priceInRobux, v2 }
	)

	local onNameUpdated = React.useCallback(function(p, p2)
		setState(p)
		setState2(p2)

		if not ref.current then
			ref.current = true
			PublishAssetAnalytics.sendFieldTouched(
				PublishAssetAnalytics.Section.BuyCreationPage,
				PublishAssetAnalytics.Element.Name
			)
		end
	end, {})

	local onTextUpdated = React.useCallback(function(p, p2)
		setState3(p)
		setState4(p2)

		if not ref2.current then
			ref2.current = true
			PublishAssetAnalytics.sendFieldTouched(
				PublishAssetAnalytics.Section.BuyCreationPage,
				PublishAssetAnalytics.Element.Description
			)
		end
	end, {})

	local function fn(p)
		local hasCompletedPurchase = p.hasCompletedPurchase
		local isShown = p.isShown

		if hasCompletedPurchase and not isShown then
			if FFlagUseSignalsForPublishAssetPrompt then
				GetIECPublishPromptStore(false).setPromptVisibility(false)
			else
				dispatch(SetPromptVisibility(false))
			end
		else
			setShowTopScrim(isShown)
			if isShown then
				setState5(false)
			end
		end
	end

	local function fn2()
		setState5(true)
	end

	React.useEffect(function()
		local windowStateChangedEvent = PurchasePrompt.windowStateChangedEvent
		local promptStateSetToNoneEvent = PurchasePrompt.promptStateSetToNoneEvent

		if windowStateChangedEvent and promptStateSetToNoneEvent then
			ref3.current = windowStateChangedEvent:Connect(fn)
			ref4.current = promptStateSetToNoneEvent:Connect(fn2)
		else
			mutedError(
				"PurchasePrompt.windowStateChangedEvent or PurchasePrompt.promptStateSetToNoneEvent is not available"
			)
		end
		PublishAssetAnalytics.sendPageLoad(PublishAssetAnalytics.Section.BuyCreationPage)

		return function()
			if ref3.current then
				ref3.current:Disconnect()
				ref3.current = nil
			else
				mutedError("windowStateChangedConnection was not established")
			end
			if ref4.current then
				ref4.current:Disconnect()
				ref4.current = nil
			else
				mutedError("promptStateSetToNoneConnection was not established")
			end
		end
	end, {})

	local formatted
	if makeupAssetType then
		formatted = RobloxTranslator:FormatByKey("Feature.Catalog.Label.Makeup")
	else
		formatted = RobloxTranslator:FormatByKey("Feature.Avatar.Label.Accessory")
	end

	local formatted2 = RobloxTranslator:FormatByKey(Constants.AvatarAssetTypeLocalized[v.accessoryType])
	local typeName = formatted .. " | " .. formatted2

	local callback = React.useCallback(
		function()
			return React.createElement(React.Fragment, nil, {
				UIListLayout = React.createElement("UIListLayout", {
					Padding = udim,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				UIPadding = React.createElement("UIPadding", {
					PaddingBottom = udim,
					PaddingTop = udim,
				}),
				EmbeddedPreview = React.createElement(ObjectViewport, {
					openPreviewView = openPreviewView,
					model = v2,
					isLoading = v2 == nil,

					useFullBodyCameraSettings = not makeupAssetType,
					fieldOfView = 30,
					LayoutOrder = 1,
					isMakeupPreview = makeupAssetType,
				}),
				DescriptionInput = React.createElement(LabeledTextBox, {
					LayoutOrder = 2,
					labelText = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Description"),
					centerText = false,
					defaultText = state3,
					maxLength = 1000,
					onTextUpdated = onTextUpdated,
					textBoxHeight = 104,
					invalidInputText = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.InvalidDescription"),
				}),
				InfoList = React.createElement(PublishInfoList, {
					typeName = typeName,
					LayoutOrder = 3,
				}),
				MakeupGrid = makeupAssetType and React.createElement(MakeupPartGrid, {
					singleDecal = v.accessoryInstance,
					singleAssetType = v.accessoryType,
					makeupEntries = { { assetType = v.accessoryType, sortOrder = 1 } },
					showAssetTypeInLabel = false,
					name = state,
					LayoutOrder = 4,
					screenSize = props.screenSize,
				}) or nil,
			})
		end,
		{ v2, v.accessoryType, state3, if makeupAssetType then state else nil, makeupAssetType, typeName }
	)

	return React.createElement(BasePublishPrompt, {
		promptBody = callback(),
		screenSize = props.screenSize,
		showingPreviewView = showingPreviewView,
		closePreviewView = closePreviewView,
		isMakeupPreview = makeupAssetType,
		asset = v2,
		nameLabel = RobloxTranslator:FormatByKey("CoreScripts.PublishAssetPrompt.Name"),
		defaultName = state,
		titleText = RobloxTranslator:FormatByKey("CoreScripts.PublishAvatarPrompt.BuyCreation"),
		onNameUpdated = onNameUpdated,
		canSubmit = canSubmit,
		onSubmit = onSubmit,
		delayInputSeconds = 3,
		priceInRobux = v.priceInRobux,
		showTopScrim = showTopScrim,
	})
end

return PublishAvatarAssetPrompt