local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Packages = CorePackages.Packages
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization
local React = require(Packages.React)
local RoactUtils = require(CorePackages.Workspace.Packages.RoactUtils)
local useAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy).useAppPolicy
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local LuauPolyfill = require(Packages.LuauPolyfill)
local setTimeout = LuauPolyfill.setTimeout
local clearTimeout = LuauPolyfill.clearTimeout
local WindowSizeSignal = require(script.Parent.Parent.Parent.Chrome.ChromeShared.Service.WindowSizeSignal)
local useWindowSizeIsLarge = require(script.Parent.Parent.Parent.Chrome.ChromeShared.Hooks.useWindowSizeIsLarge)

local UIBlox = require(Packages.UIBlox)
local Interactable = UIBlox.Core.Control.Interactable
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useStyle = UIBlox.Core.Style.useStyle
local withTooltip = UIBlox.App.Dialog.TooltipV2.withTooltip
local TooltipOrientation = UIBlox.App.Dialog.Enum.TooltipOrientation
local ControlState = UIBlox.Core.Control.Enum.ControlState
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local CameraStatusIcon = require(script.Parent.CameraStatusIcon)
local CameraStatusDot = require(script.Parent.CameraStatusDot)
local SizingUtils = require(script.Parent.Parent.Utils.SizingUtils)
local FaceChatUtils = require(script.Parent.Parent.Utils.FaceChatUtils)
local ModelUtils = require(script.Parent.Parent.Utils.ModelUtils)
local useCameraOn = require(script.Parent.Parent.Hooks.useCameraOn)
local useLocalPlayer = require(script.Parent.Parent.Hooks.useLocalPlayer)
local useTrackerMessage = require(script.Parent.Parent.Hooks.useTrackerMessage)
local useTooltipDismissal = require(script.Parent.Parent.Hooks.useTooltipDismissal)
local useScreenSize = require(CoreGui.RobloxGui.Modules.Common.Hooks.useScreenSize)
local Constants = require(script.Parent.Parent.Parent.Chrome.ChromeShared.Unibar.Constants)
local Chrome = script.Parent.Parent.Parent.Chrome
local Enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled
local Service = if Enabled() then require(Chrome.Service) else nil
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local FFlagAlignSideSheetWindowCloseRight = require(CorePackages.Workspace.Packages.SharedFlags).FFlagAlignSideSheetWindowCloseRight
local getWindowCloseButtonLayout = require(script.Parent.Parent.getWindowCloseButtonLayout)

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize
local defineFastFlag = game:DefineFastFlag("ReactDevtoolsFixTopbar", true)

local analytics = require(RobloxGui.Modules.SelfView.Analytics).new()

local iconsactionspreviewShrink = Images["icons/actions/previewShrink"]
local iconsactionspreviewExpand = Images["icons/actions/previewExpand"]

local FaceClone = require(script.Parent.FaceClone)

local function Window(props)
	local id = props.id
	local style = useStyle()

	local theme = style.Theme
	local font = style.Font

	local windowCloseButtonLayout = if FFlagAlignSideSheetWindowCloseRight then getWindowCloseButtonLayout() else nil

	local CLOSE_BUTTON_FRAME
	if FFlagTokenizeUnibarConstantsWithStyleProvider then
		CLOSE_BUTTON_FRAME = UnibarStyle.use().CLOSE_BUTTON_FRAME
	else
		CLOSE_BUTTON_FRAME = Constants.CLOSE_BUTTON_FRAME
	end

	local appPolicy = useAppPolicy(function(p)
		return p.getShowUpdatedCameraPath()
	end)

	local localization = useLocalization({
		robloxPermissionErrorHeader = "CoreScripts.TopBar.RobloxPermissionErrorHeader",
		robloxPermissionErrorBody = appPolicy and "CoreScripts.TopBar.RobloxPermissionErrorBodyTwo"
			or "CoreScripts.TopBar.RobloxPermissionErrorBody",
		dynamicAvatarMissingErrorHeader = "CoreScripts.TopBar.DynamicAvatarMissingErrorHeader",
		dynamicAvatarMissingErrorBody = "CoreScripts.TopBar.DynamicAvatarMissingErrorBody",
	})

	local cameraOn = useCameraOn()
	local trackerMessage = useTrackerMessage()

	local windowSizeIsLarge = useWindowSizeIsLarge(props.windowSize)

	local screenSize = useScreenSize()

	local vector = if FFlagTopBarSignalizeScreenSize
		then SizingUtils.getSize(screenSize, windowSizeIsLarge)
		else useSelector(function(p)
			return SizingUtils.getSize(p.displayOptions.screenSize, windowSizeIsLarge)
		end)
	React.useEffect(function()
		props.windowSize:requestSize(vector.X, vector.Y)
	end, { vector })

	local localPlayer = useLocalPlayer()

	local placeCamEnabled = React.useMemo(function()
		return FaceChatUtils.getPermissions().userCamEligible and FaceChatUtils.getPermissions().placeCamEnabled
	end)

	local headerText, bodyText, active, fn = useTooltipDismissal(2000)

	local state, setState = React.useState(true)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState(false)
	local ref = React.useRef(nil)
	local function fn2() -- 3 equivalent calls inferred from this helper
		if ref.current then
			clearTimeout(ref.current)
		end
		setState(true)
		ref.current = setTimeout(function()
			setState(false)
		end, 2000)
	end
	React.useEffect(function()
		fn2() -- inferred equivalent call

		return function()
			if ref.current then
				clearTimeout(ref.current)
			end
		end
	end, { ref })

	local function fn3(flag)
		fn2() -- inferred equivalent call
		if not FaceChatUtils.getPermissions().userCamEnabled and not flag then
			fn(localization.robloxPermissionErrorHeader, localization.robloxPermissionErrorBody)
			return
		end

		if
			localPlayer.Character
			and not ModelUtils.hasDynamicHead(localPlayer.Character)
			and not FaceChatUtils.isCameraOn()
			and not flag
		then
			fn(localization.dynamicAvatarMissingErrorHeader, localization.dynamicAvatarMissingErrorBody)
		end

		analytics:setLastCtx("SelfView")
		FaceChatUtils.toggleVideoAnimation()
	end

	local callback = React.useCallback(function()
		fn3(false)
	end, { FaceChatUtils, ModelUtils, localization, localPlayer })

	local callback2 = React.useCallback(function()
		fn2() -- inferred equivalent call
	end, { fn2, state, props.windowSize })

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		if _G.__TESTEZ_RUNNING_TEST__ then
			return
		end

		local faceClone = FaceClone(localPlayer, ref2.current)

		return function()
			if faceClone then
				faceClone()
			end
		end
	end, { localPlayer, ref2 })

	local onStateChanged = React.useCallback(function(_, p)
		setState3(p == ControlState.Hover)
	end, { setState3 })

	local onStateChanged2 = React.useCallback(function(_, p)
		setState2(p == ControlState.Hover)
	end, { setState2 })

	local onStateChanged3 = React.useCallback(function(_, p)
		setState4(p == ControlState.Hover)
	end, { setState4 })

	local callback3 = React.useCallback(function(p)
		return React.createElement(Interactable, {
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = if state3 and FaceChatUtils.getPermissions().userCamEnabled
				then style.Theme.BackgroundOnHover.Color
				else style.Theme.BackgroundUIContrast.Color,
			BackgroundTransparency = style.Theme.Overlay.Transparency,
			onStateChanged = onStateChanged,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[React.Change.AbsoluteSize] = p,
			[React.Change.AbsolutePosition] = p,
			[React.Event.Activated] = callback,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			CameraStatusIcon = React.createElement(CameraStatusIcon, {
				iconSize = UDim2.fromOffset(28, 28),
				transparency = if not FaceChatUtils.getPermissions().userCamEnabled then 0.5 else 0,
			}),
		})
	end, { onStateChanged, callback })

	return React.createElement("Frame", {
		Name = "SelfieViewFrame",
		Active = true,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
		BackgroundTransparency = 0,
		[React.Event.MouseEnter] = fn2,
		[React.Event.MouseMoved] = fn2,
		ref = ref2,
	}, {}, {
		CloseButtonWrapper = state and React.createElement("Frame", {
			ZIndex = 2,
			BackgroundTransparency = 1,
			Size = CLOSE_BUTTON_FRAME,
			AnchorPoint = if windowCloseButtonLayout then windowCloseButtonLayout.close.anchorPoint else nil,
			Position = if windowCloseButtonLayout then windowCloseButtonLayout.close.position else nil,
		}, {
			CloseButtonLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			CloseButtonInteractable = React.createElement(
				Interactable,
				{
					Size = UDim2.fromOffset(36, 36),
					BackgroundColor3 =
						if state2 then style.Theme.BackgroundOnHover.Color else style.Theme.BackgroundUIContrast.Color,
					BackgroundTransparency = 0.8,
					onStateChanged = onStateChanged2,
					[React.Event.Activated] = if Service
						then function()
							Service:toggleWindow(id)
						end
						else nil,
				},
				{
					Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					Fragment = React.createElement(React.Fragment, nil, {
						React.createElement("Frame", {
							Name = "X1",
							Position = UDim2.new(0.5, 0, 0.5, 0),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Size = UDim2.new(0, 16, 0, 2),
							BorderSizePixel = 0,
							BackgroundColor3 = style.Theme.IconEmphasis.Color,
							BackgroundTransparency = 0,
							Rotation = 45,
						}, {
							Corner = React.createElement("UICorner", {
								CornerRadius = UDim.new(1, 0),
							}),
						}),
						(React.createElement("Frame", {
							Name = "X2",
							Position = UDim2.new(0.5, 0, 0.5, 0),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Size = UDim2.new(0, 16, 0, 2),
							BorderSizePixel = 0,
							BackgroundColor3 = style.Theme.IconEmphasis.Color,
							BackgroundTransparency = 0,
							Rotation = -45,
						}, {
							Corner = React.createElement("UICorner", {
								CornerRadius = UDim.new(1, 0),
							}),
						})),
					}),
				}
			),
		}),

		ExpandButtonWrapper = if state
			then React.createElement("Frame", {
				ZIndex = 2,
				BackgroundTransparency = 1,
				Size = CLOSE_BUTTON_FRAME,
				AnchorPoint =
					if windowCloseButtonLayout then windowCloseButtonLayout.expand.anchorPoint else Vector2.new(1, 0),
				Position =
					if windowCloseButtonLayout then windowCloseButtonLayout.expand.position else UDim2.new(1, 0, 0, 0),
			}, {
				ExpandButtonLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				ExpandButtonPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 4),
					PaddingRight = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 4),
				}),
				ExpandButtonInteractable = React.createElement(
					Interactable,
					{
						Size = UDim2.fromOffset(36, 36),
						BackgroundColor3 = if state4
							then style.Theme.BackgroundOnHover.Color
							else style.Theme.BackgroundUIContrast.Color,
						BackgroundTransparency = 0.8,
						onStateChanged = onStateChanged3,
						[React.Event.Activated] = if Service
							then function()
								props.windowSize:toggleIsLarge()
							end
							else nil,
					},
					{
						Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
						ExpandImage = React.createElement(ImageSetLabel, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Size = UDim2.fromOffset(28, 28),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							Image = if windowSizeIsLarge then iconsactionspreviewShrink else iconsactionspreviewExpand,
							ImageColor3 = theme.TextEmphasis.Color,
							ImageTransparency = theme.TextEmphasis.Transparency,
						}),
					}
				),
			})
			else nil,

		Corners = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		ControlMessage = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -44),
			BackgroundColor3 = theme.BackgroundUIDefault.Color,
			AutomaticSize = Enum.AutomaticSize.XY,
			ZIndex = 2,
			BorderSizePixel = 0,
			Visible = trackerMessage.visible,
		}, {
			Corners = React.createElement("UICorner", {}),
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 8),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
			}),
			Line1 = React.createElement(StyledTextLabel, {
				text = trackerMessage.text,
				fontStyle = font.Footer,
				colorStyle = theme.TextDefault,
				textXAlignment = Enum.TextXAlignment.Center,
				layoutOrder = 1,
				size = UDim2.fromOffset(46, 36),
				TextWrapped = if defineFastFlag then nil else true,
				textWrapped = if defineFastFlag then true else nil,
			}),
			Line2 = React.createElement(StyledTextLabel, {
				text = trackerMessage.status,
				fontStyle = font.Footer,
				colorStyle = theme.ContextualPrimaryContent,
				textXAlignment = Enum.TextXAlignment.Center,
				layoutOrder = 2,
				size = UDim2.fromOffset(46, 12),
				automaticSize = Enum.AutomaticSize.Y,
			}),
		}),
		IconFrame = state and placeCamEnabled and React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = CLOSE_BUTTON_FRAME,
			Position = UDim2.fromScale(0.5, 1),
			AnchorPoint = Vector2.new(0.5, 1),
			ZIndex = 2,
		}, {
			Tooltip = withTooltip({
				headerText = headerText,
				bodyText = bodyText,
				textXAlignment = Enum.TextXAlignment.Left,
			}, {
				guiTarget = CoreGui,
				active = active,
				DisplayOrder = 101,
				preferredOrientation = TooltipOrientation.Bottom,
			}, callback3),
			Hover = React.createElement("Frame", {
				Size = UDim2.fromOffset(32, 32),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = style.Theme.BackgroundOnHover.Transparency,
				BackgroundColor3 = style.Theme.BackgroundOnHover.Color,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),
		}) or nil,
		CameraStatusDot = if cameraOn
			then React.createElement(CameraStatusDot, {
				Position = UDim2.new(1, -12, 1, -12),
				ZIndex = 2,
				Size = UDim2.fromOffset(8, 8),
			})
			else nil,

		Interactable = React.createElement(Interactable, {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			[React.Event.Activated] = callback2,
		}),
	})
end

return Window