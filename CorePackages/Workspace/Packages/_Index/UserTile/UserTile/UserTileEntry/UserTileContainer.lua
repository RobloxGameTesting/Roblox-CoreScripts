local UserTile = script:FindFirstAncestor("UserTile")
local parent = UserTile.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Cryo = require(parent.Cryo)

local DataHydration = require(parent.DataHydration)
local useSignalState = require(parent.SignalsReact).useSignalState
local Signals = require(parent.Signals)

local ComponentsUserTile = require(UserTile.Components.UserTile)
local LayoutMode = require(script.Parent.Parent.Enums.LayoutMode)

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function UserTileContainer(props)
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if props.userId and props.userId ~= "" then
				return (trustedConnectionsStore.getIsTrustedConnection(props.userId).data(p))
			end
			return nil
		end)
	end, { props.userId })

	local isTrustedConnection = useSignalState(computed)

	local props2 = React.useMemo(function()
		return Cryo.Dictionary.join(props or {}, { isTrustedConnection = isTrustedConnection })
	end, { props, isTrustedConnection })

	return React.createElement(ComponentsUserTile, props2)
end

return UserTileContainer