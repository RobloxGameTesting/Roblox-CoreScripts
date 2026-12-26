local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local t = dependencies.t
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization

local FullPageModal = UIBlox.App.Dialog.Modal.FullPageModal
local withStyle = UIBlox.Style.withStyle

local TextKeys = require(Package.Common.TextKeys)
local ContactsGlimmer = require(Package.ContactsList.Components.ContactsGlimmer)

local ContactsListLoadingView = Roact.PureComponent:extend("ContactsListLoadingView")

ContactsListLoadingView.validateProps = t.strictInterface({ screenSize = t.Vector2 })

function ContactsListLoadingView:render()
	local props = self.props
	local screenSize = props.screenSize
	return withLocalization({ titleText = TextKeys.CONTACTS_LIST_TITLE })(function(p)
		return withStyle(function(_)
			return Roact.createElement(FullPageModal, {
				title = p.titleText,
				screenSize = screenSize,
			}, {
				LoadingViewContainer = Roact.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 12),
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
					}),
					UIPadding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 24),
						PaddingBottom = UDim.new(0, 36),
					}),
					Glimmer1 = Roact.createElement(ContactsGlimmer, { layoutOrder = 1 }),
					Glimmer2 = Roact.createElement(ContactsGlimmer, { layoutOrder = 2 }),
					Glimmer3 = Roact.createElement(ContactsGlimmer, { layoutOrder = 3 }),
				}),
			})
		end)
	end)
end

return ContactsListLoadingView