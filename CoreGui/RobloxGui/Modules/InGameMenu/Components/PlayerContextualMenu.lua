local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local BaseMenu = UIBlox.App.Menu.BaseMenu

local parent = script.Parent.Parent

local FocusHandler = require(script.Parent.Connection.FocusHandler)
local RootedConnection = require(script.Parent.Connection.RootedConnection)

local flags = parent.Flags
local GetFFlagIGMGamepadSelectionHistory = require(flags.GetFFlagIGMGamepadSelectionHistory)

local PlayerContextualMenu = Roact.PureComponent:extend("PlayerContextualMenu")

PlayerContextualMenu.validateProps = t.strictInterface({
	moreActions = t.table,
	actionWidth = t.number,
	xOffset = t.number,
	yOffset = t.number,
	onClose = t.callback,
	canCaptureFocus = t.boolean,
})

function PlayerContextualMenu:init()
	self.firstOptionRef = Roact.createRef()
	self.containerRef = Roact.createRef()
end

function PlayerContextualMenu:renderContextualMenuFocusHandler(p, children)
	local isFocused = self.props.canCaptureFocus and p

	return Roact.createElement(FocusHandler, {
		isFocused = isFocused,
		didFocus = function(selectedCoreObject)
			ContextActionService:BindCoreAction(
				"player_contextual_menu_close_action",
				function(_, userInputState)
					if userInputState == Enum.UserInputState.End and self.props.onClose then
						self.props.onClose()
						return Enum.ContextActionResult.Sink
					end
					return Enum.ContextActionResult.Pass
				end,
				false,
				Enum.KeyCode.ButtonB
			)

			GuiService:RemoveSelectionGroup("player_contextual_menu_selection_parent")

			GuiService:AddSelectionParent("player_contextual_menu_selection_parent", self.containerRef:getValue())

			if GetFFlagIGMGamepadSelectionHistory() then
				GuiService.SelectedCoreObject = selectedCoreObject or self.firstOptionRef:getValue()
			else
				GuiService.SelectedCoreObject = self.firstOptionRef:getValue()
			end
		end,

		didBlur = function()
			ContextActionService:UnbindCoreAction("player_contextual_menu_close_action")
		end,
	}, children)
end

function PlayerContextualMenu:render()
	return Roact.createElement(Roact.Portal, { target = CoreGui }, {
		InGameMenuContextGui = Roact.createElement("ScreenGui", {
			DisplayOrder = 2,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, {
			RootedConnection = Roact.createElement(RootedConnection, {
				render = function(p)
					return self:renderContextualMenuFocusHandler(p, {
						MoreActionsMenu = Roact.createElement("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							[Roact.Ref] = self.containerRef,
						}, {
							BaseMenu = Roact.createElement(BaseMenu, {
								buttonProps = self.props.moreActions,
								setFirstItemRef = self.firstOptionRef,
								width = UDim.new(0, self.props.actionWidth),
								position = UDim2.fromOffset(self.props.xOffset, self.props.yOffset),
							}),
						}),
					})
				end,
			}),
		}),
	})
end

return PlayerContextualMenu