local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)

local dict = {
	["Feature.RobloxSubscription.Description.ExclusiveBenefits"] = "Lorem ipsum dolor sit amet consectetur",
	["Feature.RobloxSubscription.Action.Subscribe"] = "Lorem",
}

local function usePlaceholderLocalization(items)
	return React.useMemo(function()
		local texts = {}
		for k, item in pairs(items) do
			local v = if typeof(item) == "table" then item[1] else item
			local text = dict[v] or v
			if typeof(item) == "table" then
				for k2, v2 in pairs(item) do
					if typeof(k2) == "string" then
						text = string.gsub(text, "{" .. k2 .. "}", function()
							return tostring(v2)
						end)
					end
				end
			end
			texts[k] = text
		end
		return texts
	end, { items })
end

return usePlaceholderLocalization