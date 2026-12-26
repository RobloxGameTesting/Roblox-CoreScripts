local RobloxAppNavigation = script:FindFirstAncestor("RobloxAppNavigation")
local parent = RobloxAppNavigation.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useNavigationProps = require(script.Parent.useNavigationProps)
local types = require(script.Parent.types)

local function withNavigationProps(props)
	return function(p)
		return function(p2)
			return React.createElement(p, Cryo.Dictionary.join(p2, useNavigationProps(props)))
		end
	end
end

return withNavigationProps