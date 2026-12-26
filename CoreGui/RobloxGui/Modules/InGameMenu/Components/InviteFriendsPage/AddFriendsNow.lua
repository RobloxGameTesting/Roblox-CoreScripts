local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Package = script.Parent.Parent.Parent

local withLocalization = require(Package.Localization.withLocalization)

local Assets = require(Package.Resources.Assets)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)
local FocusHandler = require(Package.Components.Connection.FocusHandler)
local RootedConnection = require(Package.Components.Connection.RootedConnection)

local SetCurrentPage = require(Package.Actions.SetCurrentPage)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local Foundation = require(CorePackages.Packages.Foundation)
local Image = Foundation.Image
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local AddFriendsNow = Roact.PureComponent:extend("AddFriendsNow")

AddFriendsNow.validateProps = t.strictInterface({
	switchToPlayers = t.callback,
	canCaptureFocus = t.boolean,
})

function AddFriendsNow:init()
	self.buttonRef = Roact.createRef()
end

function AddFriendsNow:render()
	local props = self.props

	return withFoundationOrUIBloxStyle(function(tokens)
		return {
			Tokens = tokens,
			Font = {
				BaseSize = 1,
				Body = {
					Font = tokens.Typography.BodyLarge.Font,
					RelativeSize = tokens.Typography.BodyLarge.FontSize,
				},
			},
		}
	end, function(p)
		return withLocalization({
			noFriendsText = "CoreScripts.InGameMenu.InviteFriends.NoFriends",
			makeFriendsNow = "CoreScripts.InGameMenu.InviteFriends.MakeFriendsNow",
		})(function(p2)
			local product = p.Font.Body.RelativeSize * p.Font.BaseSize
			local y = GetTextSize(
				p2.noFriendsText,
				product,
				p.Tokens.Typography.BodyLarge.Font,
				Vector2.new(304, math.huge),
				{ addTemporaryPadding = false }
			).Y

			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 304, 1, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0),
			}, {
				Layout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				Icon = if FFlagCoreUiMigrateUIBloxToFoundation
					then Roact.createElement(Image, {
						Image = Assets.Images.AddFriend.Image,
						imageRect = {
							offset = Assets.Images.AddFriend.ImageRectOffset,
							size = Assets.Images.AddFriend.ImageRectSize,
						},
						Size = UDim2.new(0, 64, 0, 64),
						imageStyle = { Color3 = Color3.new(1, 1, 1), Transparency = 0.5 },
						LayoutOrder = 1,
					})
					else Roact.createElement(ImageSetLabel, {
						BackgroundTransparency = 1,
						Image = Assets.Images.AddFriend,
						Size = UDim2.new(0, 64, 0, 64),
						ImageTransparency = 0.5,
						LayoutOrder = 1,
					}),

				TextContainer = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, y + 20),
					LayoutOrder = 2,
				}, {
					Text = Roact.createElement(ThemedTextLabel, {
						fontKey = "Body",
						themeKey = "TextEmphasis",
						Text = p2.noFriendsText,
						Position = UDim2.new(0, 0, 0, 4),
						Size = UDim2.new(1, 0, 1, -20),
						TextXAlignment = Enum.TextXAlignment.Center,
						TextWrapped = true,
					}),
				}),

				RootedConnection = Roact.createElement(RootedConnection, {
					render = function(p)
						return Roact.createElement(FocusHandler, {
							isFocused = props.canCaptureFocus and p,

							didFocus = function()
								GuiService.SelectedCoreObject = self.buttonRef:getValue()
							end,
						}, {
							MakeFriendsButton = p and Roact.createElement(Button, {
								buttonType = ButtonType.Secondary,
								layoutOrder = 3,
								size = UDim2.new(1, 0, 0, 48),
								text = p2.makeFriendsNow,
								onActivated = props.switchToPlayers,
								buttonRef = self.buttonRef,
							}) or nil,
						})
					end,
				}),
			})
		end)
	end)
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		switchToPlayers = function()
			callback(SetCurrentPage("Players"))
		end,
	}
end)(AddFriendsNow)