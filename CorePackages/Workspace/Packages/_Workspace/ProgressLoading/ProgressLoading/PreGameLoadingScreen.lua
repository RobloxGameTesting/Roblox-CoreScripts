local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Rodux = require(parent.Rodux)
local RoactRodux = require(parent.RoactRodux)

local constants = require(parent.UIBlox).App.Style.Constants
local UiModeStyleProvider = require(parent.Style).UiModeStyleProvider
local Responsive = require(parent.Responsive)
local CachedPolicyService = require(parent.CachedPolicyService)

local LoadingScreenView = require(script.Parent.LoadingScreenView)
local isTiltLoadingScreenEnabled = require(script.Parent.TiltLoadingScreen.isTiltLoadingScreenEnabled)
local getIsPregameLoading = require(script.Parent.Stores.getIsPregameLoading)
local PregameOverride = require(script.Parent.Stores.PregameOverride)
local getJoiningPlace = require(script.Parent.getJoiningPlace)
local createNetworking = require(script.Parent.createNetworking)
local Url = require(parent.Http).Url

local EngineFeatureEnableDeferredAssetManagerService = require(ProgressLoading.Flags.EngineFeatureEnableDeferredAssetManagerService)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary

local EngineFeatureDeferredRbxmLuaControlledSwap = require(ProgressLoading.Flags.EngineFeatureDeferredRbxmLuaControlledSwap)
local FFlagPregameHoldSwitchToGame = require(ProgressLoading.Flags.FFlagPregameHoldSwitchToGame)
local useHoldSwitchToGame = require(ProgressLoading.Hooks.useHoldSwitchToGame)

local DeferredAssetManagerService =
	if EngineFeatureEnableDeferredAssetManagerService then game:GetService("DeferredAssetManagerService") else nil

local store = Rodux.Store.new(function(resolve)
	return resolve or {}
end, {})

local function onCancel()
	if DeferredAssetManagerService then
		DeferredAssetManagerService:CancelPrefetch()
	end
end

local function PregameOverrideScreen(p)
	React.useEffect(function()
		RunService:SetRobloxGuiFocused(true)
		return function()
			RunService:SetRobloxGuiFocused(false)
		end
	end, {})
	return p.override.render({ displayOrder = 9999, onCancel = onCancel })
end

local function PreGameLoadingScreen(_)
	local current = SignalsReact.useSignalState(getIsPregameLoading)
	local joiningPlaceId = if current then getJoiningPlace.getJoiningPlaceId() else 0
	local joiningUniverseId = if current then getJoiningPlace.getJoiningUniverseId() else 0
	if FFlagPregameHoldSwitchToGame and EngineFeatureDeferredRbxmLuaControlledSwap then
		useHoldSwitchToGame(current and joiningPlaceId > 0, DeferredAssetManagerService)
	end

	local override
	local ref = React.useRef(nil)
	if FFlagBuildExperienceLibrary then
		override = SignalsReact.useSignalState(PregameOverride.getPregameOverride)
		if not current then
			ref.current = nil
		elseif ref.current == nil then
			ref.current = os.clock()
		end
		local ref2 = React.useRef(current)
		React.useEffect(function()
			if ref2.current and not current then
				PregameOverride.setPregameOverride(nil)
			end
			ref2.current = current
		end, { current })
	end

	local ref2 = React.useRef(nil)
	ref2.current = Responsive.usePreferredInput()

	local productInfo, setProductInfo = React.useState(nil)
	React.useEffect(function()
		if isTiltLoadingScreenEnabled() then
			return
		end
		if joiningPlaceId <= 0 then
			setProductInfo(nil)
			return
		end
		local flag = false
		task.spawn(function()
			local success, result = pcall(function()
				return MarketplaceService:GetProductInfo(joiningPlaceId)
			end)
			if success and result and not flag then
				setProductInfo(result)
			end
		end)
		return function()
			flag = true
		end
	end, { joiningPlaceId })

	local state, setState = React.useState(0)
	React.useEffect(function()
		if isTiltLoadingScreenEnabled() then
			return
		end
		if joiningPlaceId <= 0 or joiningUniverseId > 0 then
			setState(0)
			return
		end
		local flag = false
		local text = string.format("%suniverses/v1/places/%d/universe", Url.APIS_URL, joiningPlaceId)
		createNetworking(text, "GET"):andThen(function(p)
			if not flag and p and p.responseBody and p.responseBody.universeId then
				setState(p.responseBody.universeId)
			end
		end, function() end)
		return function()
			flag = true
		end
	end, { joiningPlaceId, joiningUniverseId })

	local isSubjectToChinaPolicies, setIsSubjectToChinaPolicies = React.useState(false)
	React.useEffect(function()
		if isTiltLoadingScreenEnabled() then
			return
		end
		local flag = false
		task.spawn(function()
			local isSubjectToChinaPolicies = CachedPolicyService:IsSubjectToChinaPolicies()
			if not flag then
				setIsSubjectToChinaPolicies(isSubjectToChinaPolicies == true)
			end
		end)
		return function()
			flag = true
		end
	end, {})

	if not current or joiningPlaceId <= 0 then
		return nil
	end

	if
		FFlagBuildExperienceLibrary
		and override ~= nil
		and ref.current ~= nil
		and PregameOverride.claims(override, joiningPlaceId, ref.current)
	then
		return React.createElement(PregameOverrideScreen, { override = override })
	end

	if isTiltLoadingScreenEnabled() then
		local TiltLoadingScreenContainer = require(script.Parent.TiltLoadingScreen.TiltLoadingScreenContainer)
		return React.createElement(TiltLoadingScreenContainer, {
			key = tostring(joiningPlaceId),
			placeId = joiningPlaceId,
			deferredJoin = {
				universeId = joiningUniverseId,
				assetService = DeferredAssetManagerService,
				displayOrder = 9999,
			},
			onCancel = onCancel,
		})
	end

	local universeId = if joiningUniverseId > 0 then joiningUniverseId else state

	return React.createElement(RoactRodux.StoreProvider, { store = store }, {
		StyleProvider = React.createElement(UiModeStyleProvider, {
			style = {
				themeName = ColorMode.Dark,
				fontName = constants.FontName.Gotham,
			},
		}, {
			LoadingScreen = React.createElement(LoadingScreenView, {
				placeId = joiningPlaceId,
				universeId = universeId,
				productInfo = productInfo,
				isSubjectToChinaPolicies = isSubjectToChinaPolicies,
				preferredInputRef = ref2,
				displayOrder = 9999,
				manageRobloxGuiFocus = true,
				onCloseButtonActivated = onCancel,
				onGamepadCancel = onCancel,
			}),
		}),
	})
end

return React.memo(PreGameLoadingScreen)