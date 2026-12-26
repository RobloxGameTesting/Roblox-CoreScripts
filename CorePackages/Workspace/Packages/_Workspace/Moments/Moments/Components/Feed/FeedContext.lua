local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local FeedTypes = require(script.Parent.FeedTypes)

local context = React.createContext(nil)

local function useFeed()
	local context2 = React.useContext(context)
	if context2 == nil then
		error("useFeed must be used within a Feed")
	end
	return context2
end

local function useFeedOptional()
	return React.useContext(context)
end

return {
	FeedContext = context,
	useFeed = useFeed,
	useFeedOptional = useFeedOptional,
}