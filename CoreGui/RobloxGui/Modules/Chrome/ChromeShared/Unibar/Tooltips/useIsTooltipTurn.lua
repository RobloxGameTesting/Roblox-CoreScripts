local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)

local TooltipContext = require(script.Parent.TooltipContext)
local TooltipProvider = require(script.Parent.TooltipProvider)

function useIsTooltipTurn(p: string)
	local tooltip = React.useContext(TooltipContext)

	return tooltip and tooltip.isCurrentTooltip(p)
end

return useIsTooltipTurn