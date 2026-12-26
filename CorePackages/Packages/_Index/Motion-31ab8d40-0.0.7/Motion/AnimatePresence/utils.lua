-- 5 of 5 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Packages = Motion.Parent
local React = require(Packages.React)

local function getChildKey(child)
	if child == nil then
		return nil
	end

	if type(child) ~= "table" then
		return nil
	end

	if child.key ~= nil then
		return child.key
	end

	if child.props and child.props.key ~= nil then
		return child.props.key
	end

	return nil
end

local function useIdFallback(): string
	local id = tostring(math.random(1_000_000))
	if id == nil then
		return "id-" .. id
	end
	return id
end

local function onlyElements(children)
	local filtered = {}

	React.Children.forEach(children, function(child)
		if React.isValidElement(child) then
			table.insert(filtered, child)
		end
	end)

	return filtered
end

return {
	getChildKey = getChildKey,
	onlyElements = onlyElements,
	useIdFallback = useIdFallback,
}