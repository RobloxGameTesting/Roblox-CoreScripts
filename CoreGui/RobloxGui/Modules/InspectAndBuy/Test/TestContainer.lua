local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Package = script.Parent.Parent
local parent = Package.Parent
local InspectAndBuyReducer = require(Package.Reducers.InspectAndBuyReducer)
local Constants = require(Package.Constants)
local CompactView = require(Package.CompactView)
local WideView = require(Package.WideView)
local renderWithCoreScriptsStyleProvider = require(parent.Common.renderWithCoreScriptsStyleProvider)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)

local TestContainer = Roact.Component:extend("TestContainer")

function TestContainer:init()
	self.store = self.props.overrideStore or Rodux.Store.new(InspectAndBuyReducer, {}, { Rodux.thunkMiddleware })

	self.views = {}
	self.views[Constants.View.Compact] = CompactView
	self.views[Constants.View.Wide] = WideView
end

function TestContainer:render()
	local count = 0
	for _, _ in self.props[Roact.Children] do
		count += 1
	end
	assert(count > 0, "TestContainer: no children provided, nothing will be tested")

	return Roact.createElement(InspectAndBuyContext.Provider, { value = self.views }, {
		Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
			ThemeProvider = renderWithCoreScriptsStyleProvider({
				InspectMenu = Roact.createElement("ScreenGui", {}, self.props[Roact.Children]),
			}),
		}),
	})
end

return TestContainer