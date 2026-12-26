local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes

local React = require(parent.React)

local function fn(p)
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = p.index,
	})
end
local memo = React.memo(fn)

local function renderBlankTile(props)
	return React.createElement(memo, props), GameCollectionItemTypes.GameCollectionItemType.Blank
end

return renderBlankTile