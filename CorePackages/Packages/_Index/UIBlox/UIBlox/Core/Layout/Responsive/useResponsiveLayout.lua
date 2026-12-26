local parent = script.Parent
local parent2 = parent.Parent.Parent.Parent
local parent3 = parent2.Parent

local React = require(parent3.React)

local ResponsiveLayoutContext = require(parent.ResponsiveLayoutContext)
local ResponsiveLayoutConfigReader = require(parent.ResponsiveLayoutConfigReader)

return function(p: string, kind: string?)
	local responsiveLayout = React.useContext(ResponsiveLayoutContext)
	return ResponsiveLayoutConfigReader.getValue({
		config = responsiveLayout.config,
		breakpoint = responsiveLayout.breakpoint,
		kind = kind or responsiveLayout.kind,
	}, p)
end