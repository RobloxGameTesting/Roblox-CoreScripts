local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local GameInvite = script:FindFirstAncestor("GameInvite")
local Components = GameInvite.Components
local Context = GameInvite.Context
local Actions = GameInvite.State.Actions
local parent = GameInvite.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local ReactRoblox = require(parent.ReactRoblox)
local Promise = require(parent.Promise)
local GetGameNameAndDescription = require(parent.GameDetailRodux).GetGameNameAndDescription

local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local gameInviteModalType = require(GameInvite.gameInviteModalType)
local GameInviteModalManager = require(GameInvite.GameInviteModalManager)
local GameInviteModalLayoutProvider = require(Context.GameInviteModalLayoutProvider)
local GameInviteModalWindow = require(Components.GameInviteModalWindow)
local GameInviteContentWrapper = require(Components.GameInviteContentWrapper)
local GameInviteDependencies = require(GameInvite.GameInviteDependencies)
local GameInviteConstants = require(GameInvite.GameInviteConstants)
local ResetUserInviteStatus = require(Actions.ResetUserInviteStatus)

local VrCompatibility = require(parent.VrCompatibility)
local VRReadyWrapper = VrCompatibility.VRReadyWrapper
local VRConstants = VrCompatibility.VRConstants

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local networkImpl = GameInviteDependencies.networkImpl

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForGameInvitesStatus = SharedFlags.FFlagUseSignalsForGameInvitesStatus

local getGameInvitesStatusStore =
	if FFlagUseSignalsForGameInvitesStatus then require(parent.NotificationsCommon).GetGameInvitesStatusStore else nil

local GetFFlagEnableGameInviteModalVRSupport = SharedFlags.GetFFlagEnableGameInviteModalVRSupport
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local FFlagEnableInExperienceUIPCVRFix = SharedFlags.FFlagEnableInExperienceUIPCVRFix
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local useInviteFriendsAreaBesideSideSheet = require(GameInvite.utils.useInviteFriendsAreaBesideSideSheet)

local Responsive
local UIManager
local panelType
local useStyleSheet
if isInExperienceUIVREnabled then
	Responsive = require(parent.Responsive)

	useStyleSheet = if FFlagEnableInExperienceUIPCVRFix then require(parent.Foundation).Hooks.useStyleSheet else nil

	local VrSpatialUi = require(parent.VrSpatialUi)
	UIManager = VrSpatialUi.UIManager
	panelType = VrSpatialUi.Constants.PanelType
end

local customEventHandlers = {
	[FocusNavigationEventNameEnum.NavigateBack] = {
		handler = InputHandlers.onRelease(function(object)
			GameInviteModalManager:closeModal()
			object:cancel()
		end),
	},
}

local function GameInviteModal(p)
	local state, setState = React.useState(false)
	local isLoading, setIsLoading = React.useState(false)

	local options, setOptions = React.useState({})
	local gameDetails, setGameDetails = React.useState({})
	local serverType, setServerType = React.useState("")

	local flag = not RunService:IsStudio()
	local isCoreScripts = p.renderLocation == GameInviteConstants.RenderLocation.CoreScripts
	local isUniversalApp = p.renderLocation == GameInviteConstants.RenderLocation.UniversalApp
	local dispatch = useDispatch()
	local inviteFriendsAreaBesideSideSheet
	if FFlagKeepSideSheetOpenBesideMenu then
		inviteFriendsAreaBesideSideSheet = useInviteFriendsAreaBesideSideSheet()
	end

	local isSpatial
	local styleSheet
	if isInExperienceUIVREnabled then
		isSpatial = Responsive.useIsSpatial()
		styleSheet = if FFlagEnableInExperienceUIPCVRFix then useStyleSheet() else nil
	end

	local function onEvent(p, p2, p3)
		setState(p)
		setIsLoading(p2 or false)
		if p3 then
			setOptions(p3)
		end

		if FFlagUseSignalsForGameInvitesStatus then
			if isUniversalApp and not p then
				getGameInvitesStatusStore(false).reset()
			end
		elseif isUniversalApp and not p and dispatch then
			dispatch(ResetUserInviteStatus())
		end
	end
	React.useEffect(function()
		local eventConnection = GameInviteModalManager.ToggleGameInviteModalEvent.Event:Connect(onEvent)
		return function()
			eventConnection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if isCoreScripts then
			local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
				if state then
					if FFlagKeepSideSheetOpenBesideMenu then
						GameInviteModalManager:closeModalKeepingSideSheet()
					else
						GameInviteModalManager:closeModal()
					end
				end
			end)
			return function()
				menuOpenedConnection:Disconnect()
			end
		end
		return function() end
	end, { state, isCoreScripts })

	React.useEffect(function()
		if flag and state and isCoreScripts then
			if serverType == "" then
				Promise.try(function()
					local getServerType = RobloxReplicatedStorage:WaitForChild("GetServerType", 2)
					return getServerType:InvokeServer()
				end):andThen(function(p)
					setServerType(p)
				end)
			end

			if GetGameNameAndDescription and not gameDetails.Created then
				GetGameNameAndDescription(networkImpl, game.GameId):andThen(function(p)
					setGameDetails(p)
				end)
			end
		end
	end, { state })

	if state then
		local displayOrder
		if inviteFriendsAreaBesideSideSheet then
			displayOrder = require(parent.InExperienceSideSheetStore.Constants).SideSheetDisplayOrder + 1
		else
			displayOrder = p.displayOrder
		end

		local modalWindowContainer = React.createElement(GameInviteModalWindow, {}, {
			GameInviteModalContentWrapper = React.createElement(GameInviteContentWrapper, {
				options = options,
				serverType = serverType,
				gameDetails = gameDetails,
				isLoading = isLoading,
				isCoreScript = isCoreScripts,
				disableSelectionParentManagement = isUniversalApp,
				hideCloseButton = options.hideCloseButton,
			}),
		})

		if GetFFlagEnableGameInviteModalVRSupport() and isUniversalApp then
			return React.createElement(VRReadyWrapper, {
				component = "ScreenGui",
				props = {
					DisplayOrder = displayOrder,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					IgnoreGuiInset = true,
					Name = GameInviteConstants.ParentComponentName,
				},
				vrProps = {
					partSize = VRConstants.MainScreenSize,
					offset = CFrame.new(VRConstants.MainScreenPosition) * CFrame.fromEulerAnglesXYZ(0, -math.pi, 0),
					virtualScreenSize = VRConstants.MainScreenResolution,
					panelName = "GameInviteMenu",
					curvature = VRConstants.MainScreenCurvature,
				},
			}, {
				GameInviteModalLayoutProvider = React.createElement(
					GameInviteModalLayoutProvider,
					{ isCoreScript = isCoreScripts },
					{
						ModalWindowContainer = if isUniversalApp
							then React.createElement(FocusNavigableSurfaceWrapper, {
								surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
								isAutoFocusRoot = true,
								isIsolated = true,
								isFocusable = true,
								customEventHandlers = customEventHandlers,
							}, { ModalWindowContainer = modalWindowContainer })
							else modalWindowContainer,
					}
				),
			})
		end
		if isInExperienceUIVREnabled and isSpatial then
			local panelObject = UIManager.getInstance():getPanelObject(panelType.MoreMenu)

			local panelSizeInPixel
			if FFlagEnableInExperienceUIPCVRFix then
				panelSizeInPixel = UIManager.getInstance():getPanelSizeInPixel(panelType.MoreMenu)
			end

			return ReactRoblox.createPortal({
				FoundationStyleLink = if FFlagEnableInExperienceUIPCVRFix
					then React.createElement("StyleLink", { StyleSheet = styleSheet })
					else nil,

				GameInviteModalLayoutProvider = React.createElement(GameInviteModalLayoutProvider, {
					isCoreScript = isCoreScripts,
					screenSizeOverride = if FFlagEnableInExperienceUIPCVRFix then panelSizeInPixel else nil,
				}, {
					ModalWindowContainer = React.createElement(GameInviteModalWindow, {
						isSpatialPanel = if FFlagKeepSideSheetOpenBesideMenu then true else nil,
					}, {
						GameInviteModalContentWrapper = React.createElement(GameInviteContentWrapper, {
							options = options,
							serverType = serverType,
							gameDetails = gameDetails,
							isLoading = isLoading,
							isCoreScript = isCoreScripts,
						}),
					}),
				}),
			}, panelObject)
		end
		return React.createElement("ScreenGui", {
			DisplayOrder = displayOrder,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			Name = GameInviteConstants.ParentComponentName,
		}, {
			GameInviteModalLayoutProvider = React.createElement(
				GameInviteModalLayoutProvider,
				{ isCoreScript = isCoreScripts },
				{
					ModalWindowContainer = if isUniversalApp
						then React.createElement(FocusNavigableSurfaceWrapper, {
							surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
							isAutoFocusRoot = true,
							isFocusable = true,
							isIsolated = true,
							customEventHandlers = customEventHandlers,
						}, { ModalWindowContainer = modalWindowContainer })
						else modalWindowContainer,
				}
			),
		})
	end

	return nil
end

return GameInviteModal