local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local editProfileBackgroundTopBar = require(EditProfileBackground.Components.editProfileBackgroundTopBar)
local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local SelectionCarousel = require(EditProfileBackground.Components.SelectionCarousel)
local DisplayBackground = require(EditProfileBackground.Components.DisplayBackground)
local ProfileCustomizationNetworking = require(EditProfileBackground.Networking.ProfileCustomizationNetworking)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local Foundation = require(parent.Foundation)
local View = Foundation.View
local SocialToast = require(parent.SocialToast)
local ErrorHandling = require(EditProfileBackground.Common.ErrorHandling)
local Constants = require(EditProfileBackground.Common.Constants)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)
local Cryo = require(parent.Cryo)

local Analytics = require(EditProfileBackground.Analytics)
local useAnalytics = Analytics.useAnalytics
local EventNames = Analytics.EventNames
local ErrorTypes = Analytics.ErrorTypes

local backgroundAssetId = Constants.BACKGROUND_ASSET_IDS[1]

local DEFAULT_ERROR_MESSAGES = ErrorHandling.DEFAULT_ERROR_MESSAGES

local InsertService = game:GetService("InsertService")

local function preloadBackgroundAssets(analytics) -- 1 equivalent call inferred from this helper
	task.spawn(function()
		local joined = Cryo.Dictionary.join(
			Constants.DEFAULT_BACKGROUND_ASSET_IDS,
			Cryo.List.filter(Constants.BACKGROUND_ASSET_IDS, function(backgroundAssetId2)
				return backgroundAssetId2 ~= backgroundAssetId
			end)
		)

		for _, v in ipairs(joined) do
			local success, result = pcall(function()
				return InsertService:LoadAsset(v)
			end)

			if success and result then
				result:Destroy()
			else
				analytics.fireAnalyticsEvent(EventNames.EditProfileBackgroundFailure, {
					errorType = ErrorTypes.AssetPreloadFailed,
				})
			end
		end
	end)
end

local function EditProfileBackgroundPage(props)
	local screenSize = useScreenSize()
	local localUserId = useLocalUserId()

	local dispatch = useDispatch()
	local openToast = SocialToast.useOpenToast()
	local analytics = useAnalytics()

	local result = useSelector(function(p)
		return if p.GlobalGuiInset then p.GlobalGuiInset.bottom + 5 else 0
	end)

	useEffectOnMount(function()
		analytics.fireAnalyticsEvent(EventNames.EditProfileBackgroundOpened)

		local startTime = tick()

		preloadBackgroundAssets(analytics) -- inferred equivalent call

		local now = tick()
		local elapsed = now - startTime

		analytics.fireAnalyticsEvent(EventNames.EditProfileBackgroundLoadingStage, {
			statValue = elapsed,
			status = "loaded",
		})
	end)

	local assetId
	if props.profileBackgroundData and props.profileBackgroundData.assetId then
		assetId = props.profileBackgroundData.assetId
	else
		assetId = backgroundAssetId
	end

	local state, setState = React.useState(nil)

	local currentBackgroundId = state or assetId

	local result2 = React.useMemo(function()
		local x = math.min(640, screenSize.X)
		local buttonsPerRow = if x >= 540 then 8 else 4
		local numRows = math.ceil(8 / buttonsPerRow)
		local buttonSize = (x - 32 - (buttonsPerRow - 1) * 16) / buttonsPerRow
		local carouselHeight = numRows * buttonSize + (numRows + 1) * 16
		local contentAreaHeight = screenSize.Y - 48 - 40 - 24 - result
		return {
			width = x,
			buttonSize = buttonSize,
			carouselHeight = carouselHeight,
			contentAreaHeight = contentAreaHeight,
			displayBackgroundHeight = contentAreaHeight - carouselHeight,

			buttonsPerRow = buttonsPerRow,
			numRows = numRows,
		}
	end, { screenSize, result })

	local navigation = useNavigation()

	local function onClose() -- 1 equivalent call inferred from this helper
		if props.onBackgroundChanged then
			props.onBackgroundChanged()
		end
		navigation.goBack()
	end

	local function onBackgroundSelected(p: number)
		analytics.fireAnalyticsEvent(EventNames.BackgroundSelected, { backgroundId = p })

		setState(p)

		task.spawn(function()
			local v = {
				profileEntity = {
					id = tostring(localUserId),
					type = "User",
				},
				customizedComponents = {
					profileBackground = { assetId = p },
				},
			}

			dispatch(ProfileCustomizationNetworking.UpdateProfileCustomization.API(v))
				:andThen(function(_)
					if props.onBackgroundChanged then
						props.onBackgroundChanged()
					end
				end)
				:catch(function(err)
					analytics.fireAnalyticsEvent(EventNames.EditProfileBackgroundFailure, {
						errorType = ErrorTypes.BackgroundSaveFailed,
						errorCode = tostring(err and err.StatusCode or "unknown"),
					})
					openToast({
						toastTitle = DEFAULT_ERROR_MESSAGES.SAVE_BACKGROUND,
						iconImage = { Image = "icons/actions/error" },
					})
				end)
		end)
	end

	return React.createElement(FocusNavigableSurfaceWrapper, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = true,
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose() -- inferred equivalent call
					object:cancel()
				end),
			},
		},
	}, {
		React.createElement(
			View,
			{ tag = "size-full bg-surface-0 anchor-top-right position-top-right" },
			{
				SizeConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(640, math.huge),
				}),

				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 24),
				}),

				TopPadding = React.createElement(View, { tag = "size-full-500" }),

				TopBar = React.createElement(editProfileBackgroundTopBar, {
					layoutOrder = 1,
					onClose = onClose,
				}),

				ContentArea = React.createElement(View, {
					Size = UDim2.new(1, 0, 0, result2.contentAreaHeight),
					LayoutOrder = 2,
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 0),
					}),
					BackgroundDisplay = React.createElement(DisplayBackground, {
						LayoutOrder = 1,
						height = result2.displayBackgroundHeight,
						currentBackgroundId = currentBackgroundId,
						userId = tonumber(localUserId),
						analytics = analytics,
					}),
					SelectionCarousel = React.createElement(SelectionCarousel, {
						LayoutOrder = 2,
						height = result2.carouselHeight,
						width = result2.width,
						buttonSize = result2.buttonSize,
						buttonsPerRow = result2.buttonsPerRow,
						numRows = result2.numRows,
						onBackgroundSelected = onBackgroundSelected,
						currentBackgroundId = currentBackgroundId,
					}),
				}),
			}
		),
	})
end

return EditProfileBackgroundPage