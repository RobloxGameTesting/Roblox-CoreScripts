local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")

local Foundation = require(CorePackages.Packages.Foundation)
local useTokens = Foundation.Hooks.useTokens
local UIBlox = require(CorePackages.Packages.UIBlox)
local React = require(CorePackages.Packages.React)
local ScrollingListTable = UIBlox.App.Table.ScrollingListTable
local CellHeadDetail = UIBlox.App.Table.CellHeadDetail
local Cell = UIBlox.App.Table.Cell
local CellTailDescription = UIBlox.App.Table.CellTailDescription
local ModalWindow = UIBlox.App.Dialog.Modal.ModalWindow
local Dash = require(CorePackages.Packages.Dash)
local Cryo = require(CorePackages.Packages.Cryo)
local useStyle = UIBlox.Core.Style.useStyle
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport

local Images = UIBlox.App.ImageSet.Images

local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider
local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local GetFFlagModalSelectorCloseButton = require(AbuseReportMenu.Flags.GetFFlagModalSelectorCloseButton)
local GetFFlagLuaAppEnableOpenTypeSupport = SharedFlags.GetFFlagLuaAppEnableOpenTypeSupport

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local Responsive
local UIManager
local panelType
if isInExperienceUIVREnabled then
	Responsive = require(CorePackages.Workspace.Packages.Responsive)
	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	UIManager = VrSpatialUi.UIManager
	panelType = VrSpatialUi.Constants.PanelType
end

local function ModalBaseSelectorDialog(props)
	local tokens = useTokens()
	local style = useStyle()
	local theme = style.Theme

	local size_1000 = style.Tokens.Size.Size_1000
	local min

	if isInExperienceUIVREnabled then
		local isSpatial = Responsive.useIsSpatial()
		local v = props.viewportHeight
		if isSpatial then
			local panelObject = UIManager.getInstance():getPanelObject(panelType.MoreMenu)
			v = panelObject.AbsoluteSize.Y
		end
		min = math.min(#props.cellData * tokens.Size.Size_1000, v - 80 - 24)
	else
		min = math.min(#props.cellData * tokens.Size.Size_1000, props.viewportHeight - 80 - 24)
	end

	local yOffset = min + 24
	local offset = 0
	local yOffset2 = 0

	local children = {
		Paddings = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	}

	if GetFFlagModalSelectorCloseButton() then
		yOffset = min + 48 + size_1000
		offset = 12
		yOffset2 = -36
		children = Cryo.Dictionary.join(children, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = 0,
			}),
			Header = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, size_1000),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
				}),
				CloseButton = React.createElement(IconButton, {
					size = UDim2.fromOffset(0, 0),
					iconSize = IconSize.Medium,
					icon = Images["icons/navigation/close"],
					onActivated = function()
						props.onClose()
					end,
				}),
			}),
			Divider = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = style.Theme.Divider.Transparency,
				BackgroundColor3 = style.Theme.Divider.Color,
				BorderSizePixel = 0,
				LayoutOrder = 2,
			}),
		})
	end

	children = Cryo.Dictionary.join(children, {
		SelectorFrame = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, yOffset2),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		}, {
			Paddings = React.createElement("UIPadding", { PaddingTop = UDim.new(0, offset) }),
			ModalSelector = React.createElement(ScrollingListTable, {
				selectable = false,
				size = UDim2.new(1, 0, 1, 0),
				cells = Dash.map(props.cellData, function(props2)
					return React.createElement(Cell, {
						head = React.createElement(CellHeadDetail, {
							labelText = props2.label,
							subLabelText = props2.subLabel,
							openTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport()
								then OpenTypeSupport:getUserNameStylisticAlternative()
								else nil,
						}),

						tail = React.createElement(CellTailDescription, {
							text = "",
							showArrow = false,
						}),
						background = React.createElement("Frame", {
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
						}),
						size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
						userInteractionEnabled = true,
						onActivated = function()
							props.onSelect(props2.label, props2.subLabel, props2.identifier)
							props.onClose()
						end,
					})
				end),
			}),
		}),
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 0),
	}, {
		Overlay = if props.isShown
			then React.createElement("TextButton", {
				Selectable = false,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				BackgroundColor3 = theme.Overlay.Color,
				BackgroundTransparency = theme.Overlay.Transparency,
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 10,
				Text = "",
				[React.Event.Activated] = function()
					props.onClose()
				end,
			}, {
				Modal = React.createElement(ModalWindow, {
					isFullHeight = false,
					screenSize = Vector2.new(props.viewportWidth, props.viewportHeight),
				}, {
					ModalContent = React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, yOffset),
						BackgroundTransparency = 0,
						BackgroundColor3 = theme.BackgroundDefault.Color,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 20),
					}, children),
				}),
			})
			else nil,
	})
end

function DialogWrapper(props)
	return React.createElement(CoreScriptsRootProvider, {}, {
		FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isIsolated = true,
			isAutoFocusRoot = true,
		}, {
			DialogContainer = React.createElement(ModalBaseSelectorDialog, props),
		}),
	})
end

return DialogWrapper