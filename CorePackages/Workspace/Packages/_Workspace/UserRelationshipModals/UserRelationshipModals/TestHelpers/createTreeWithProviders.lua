local UserRelationshipModals = script:FindFirstAncestor("UserRelationshipModals")
local parent = UserRelationshipModals.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RoactRodux = require(parent.RoactRodux)
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Rodux = require(parent.Rodux)

local mockLocalization = require(script.Parent.mockLocalization)

local function createTreeWithProviders(component, p)
	local store = if p ~= nil
		then p.store
		else Rodux.Store.new(function()
			return {
				UserRelationshipModals = {
					LocalUserId = 456,
					NetworkStatus = {},
				},
			}
		end, {}, { Rodux.thunkMiddleware })

	return React.createElement(LocalizationProvider, { localization = mockLocalization }, {
		Provider = React.createElement(Foundation.FoundationProvider, {
			colorMode = "Dark",
			preferences = { reducedMotion = true },
		}, {
			React.createElement(RoactRodux.StoreProvider, { store = store }, {
				component = component,
			}),
		}),
	})
end

return createTreeWithProviders