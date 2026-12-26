-- 9 of 9 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there

local Motion = script.Parent.Parent
local Packages = Motion.Parent
local React = require(Packages.React)
local PresenceChild = require(script.Parent.PresenceChild)
local PresenceStateEnum = require(Motion.Enums.PresenceState)

local function getCompositeKey(dictionaryKey: string, child): string -- 2 equivalent calls inferred from this helper
	if typeof(child) == "table" and child.props and child.props.presenceId then
		return string.format("%s:%s", dictionaryKey, tostring(child.props.presenceId))
	end
	return dictionaryKey
end

local function AnimatePresence(props)
	local children = props.children
	local childData = if props.childData ~= nil then props.childData else nil
	local onExitComplete = if props.onExitComplete ~= nil then props.onExitComplete else nil

	local presenceEntries, setPresenceEntries = React.useState({})
	local pendingExitsRef = React.useRef({})

	React.useEffect(function()
		local updates = {}

		if children ~= nil and typeof(children) == "table" then
			for key, child in pairs(children) do
				if typeof(child) == "table" and child.type ~= nil then
					updates[getCompositeKey(key, child)] = { -- inferred equivalent call
						type = PresenceStateEnum.Entering,
						component = child,
						dictionaryKey = key,
					}
				end
			end
		end

		for compositeKey, entry in pairs(presenceEntries) do
			local isPresent = false

			if children ~= nil and typeof(children) == "table" then
				for key, child in pairs(children) do
					if
						typeof(child) == "table"
						and child.type ~= nil
						and getCompositeKey(key, child) == compositeKey -- inferred equivalent call
					then
						isPresent = true
						break
					end
				end
			end

			if not isPresent and entry.isPresent then
				updates[compositeKey] = {
					type = PresenceStateEnum.Exiting,
					component = entry.component,
					dictionaryKey = entry.dictionaryKey,
				}
			end
		end

		if next(updates) ~= nil then
			setPresenceEntries(function(prev)
				local newEntries = table.clone(prev)

				for compositeKey, update in pairs(updates) do
					if update.type == PresenceStateEnum.Entering then
						newEntries[compositeKey] = {
							isPresent = true,
							component = update.component,
							safeToRemove = false,
							dictionaryKey = update.dictionaryKey,
						}
					elseif
						update.type == PresenceStateEnum.Exiting
						and newEntries[compositeKey]
						and newEntries[compositeKey].isPresent
					then
						newEntries[compositeKey] = {
							isPresent = false,
							component = update.component,
							safeToRemove = false,
							dictionaryKey = update.dictionaryKey,
						}
						pendingExitsRef.current[compositeKey] = true
					end
				end

				return newEntries
			end)
		end
	end, { children })

	local handleExitComplete = React.useCallback(function(compositeKey)
		if pendingExitsRef.current[compositeKey] then
			pendingExitsRef.current[compositeKey] = nil

			setPresenceEntries(function(prev)
				local newEntries = table.clone(prev)
				if newEntries[compositeKey] then
					newEntries[compositeKey] = {
						isPresent = false,
						component = newEntries[compositeKey].component,
						safeToRemove = true,
						dictionaryKey = newEntries[compositeKey].dictionaryKey,
					}
				end
				return newEntries
			end)
		end
	end, {})

	React.useEffect(function()
		local entriesToCleanup = {}
		local hasEntriesForCleanup = false

		for compositeKey, entry in pairs(presenceEntries) do
			if entry.safeToRemove then
				hasEntriesForCleanup = true
				entriesToCleanup[compositeKey] = true
			end
		end

		if hasEntriesForCleanup then
			setPresenceEntries(function(prev)
				local newEntries = {}
				for compositeKey, entry in pairs(prev) do
					if not entriesToCleanup[compositeKey] then
						newEntries[compositeKey] = entry
					elseif onExitComplete then
						onExitComplete(compositeKey)
					end
				end

				return newEntries
			end)
		end
	end, { presenceEntries })

	local renderedComponents = {}
	for compositeKey, entry in pairs(presenceEntries) do
		if not entry.safeToRemove then
			table.insert(
				renderedComponents,
				React.createElement(PresenceChild, {
					key = compositeKey,
					presenceId = compositeKey,
					isPresent = entry.isPresent,
					onExitComplete = function()
						handleExitComplete(compositeKey)
					end,
					childData = childData,
					children = entry.component,
				}, entry.component)
			)
		end
	end

	return React.createElement(React.Fragment, {}, renderedComponents)
end

return AnimatePresence