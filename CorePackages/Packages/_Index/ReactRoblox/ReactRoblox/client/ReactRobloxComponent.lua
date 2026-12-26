-- 1 of 2 functions is the same as in ReactRoblox 17.3.14 (Roblox/react-luau, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Object = LuauPolyfill.Object

local RobloxComponentProps = require(script.Parent.roblox.RobloxComponentProps)

local ReactRobloxHostTypesroblox = require(script.Parent["ReactRobloxHostTypes.roblox"])

local ReactRobloxComponent = {}

ReactRobloxComponent.setInitialProperties = RobloxComponentProps.setInitialProperties

function ReactRobloxComponent.diffProperties(domElement, tag: string, lastRawProps, nextRawProps, rootContainerElement)
	local updatePayload

	for propKey, _ in lastRawProps do
		if nextRawProps[propKey] ~= nil then
			continue
		end

		updatePayload = updatePayload or table.create(2)
		table.insert(updatePayload, propKey)
		table.insert(updatePayload, Object.None)
	end

	for propKey, nextProp in nextRawProps do
		local lastProp = if lastRawProps ~= nil then lastRawProps[propKey] else nil
		if nextProp == lastProp then
			continue
		end

		updatePayload = updatePayload or table.create(2)
		table.insert(updatePayload, propKey)
		table.insert(updatePayload, nextProp)
	end

	return updatePayload
end

ReactRobloxComponent.updateProperties = RobloxComponentProps.updateProperties
ReactRobloxComponent.cleanupHostComponent = RobloxComponentProps.cleanupHostComponent

return ReactRobloxComponent