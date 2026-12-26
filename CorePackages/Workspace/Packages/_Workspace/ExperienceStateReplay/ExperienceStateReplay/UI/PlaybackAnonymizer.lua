local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local PlaybackAnonymizer = {}
local dict = {}
local currentText

local function isNameCharacter(text: string): boolean -- 2 equivalent calls inferred from this helper
	return string.match(text, "[%w_]") ~= nil
end

local function findWholeName(text: string, text2: string, position: number)
	if text2 == "" then
		return nil, nil
	end

	local text3 = string.lower(text)
	local pattern = string.lower(text2)
	while true do
		local start, finish = string.find(text3, pattern, position, true)
		if start == nil or finish == nil then
			return nil, nil
		end

		local text4 = if start > 1 then string.sub(text, start - 1, start - 1) else ""
		local text5 = if finish < #text then string.sub(text, finish + 1, finish + 1) else ""
		local flag = text4 == "" or not isNameCharacter(text4) -- inferred equivalent call
		local flag2 = text5 == "" or not isNameCharacter(text5) -- inferred equivalent call
		if flag and flag2 then
			return start, finish
		end
		position = start + 1
	end
end

function PlaybackAnonymizer.resolveName(key: string)
	return dict[key]
end

function PlaybackAnonymizer.failureReason()
	return currentText
end

function PlaybackAnonymizer.start(data)
	local roots = if data and data.root
		then { data.root }
		elseif data and data.roots
		then data.roots
		else { Workspace, Players, CoreGui }

	local players = if data and data.players then data.players else Players:GetPlayers()

	local fn = if data and data.connectPlayerAdded
		then data.connectPlayerAdded
		else function(onPlayerAdded)
			local playerAddedConnection = Players.PlayerAdded:Connect(onPlayerAdded)
			return function()
				playerAddedConnection:Disconnect()
			end
		end

	local dict2 = {}
	local texts = {}
	local object = setmetatable({}, { __mode = "k" })
	local textsByUserId = {}
	local nameSet = {}

	local set = {}
	local object2 = setmetatable({}, { __mode = "k" })
	local set2 = {}
	local object3 = setmetatable({}, { __mode = "k" })
	local list = {}
	local count = 1
	local debounce = false
	local flag = false
	dict = dict2
	currentText = nil
	for _, player in players do
		if type(player.Name) == "string" and player.Name ~= "" then
			nameSet[string.lower(player.Name)] = true
		end
		if type(player.DisplayName) == "string" and player.DisplayName ~= "" then
			nameSet[string.lower(player.DisplayName)] = true
		end
	end

	local function anonymizeText(text: string): string
		local list = {}
		local v = 1
		while v <= #text do
			local minWholeName
			local foundFinish
			local entry
			for _, text2 in texts do
				local wholeName, finish = findWholeName(text, text2, v)
				if wholeName ~= nil and (minWholeName == nil or wholeName < minWholeName) then
					minWholeName = wholeName
					foundFinish = finish
					entry = dict2[text2]
				end
			end
			if minWholeName == nil or foundFinish == nil or entry == nil then
				table.insert(list, string.sub(text, v))
				break
			end
			table.insert(list, string.sub(text, v, minWholeName - 1))
			table.insert(list, entry)
			v = foundFinish + 1
		end
		return table.concat(list)
	end

	local function anonymizeRichText(text: string): string
		local list = {}
		local v = 1
		while v <= #text do
			local start, finish = string.find(text, "<[^<>]*>", v)
			if start == nil or finish == nil then
				table.insert(list, anonymizeText(string.sub(text, v)))
				break
			end
			table.insert(list, anonymizeText(string.sub(text, v, start - 1)))
			table.insert(list, string.sub(text, start, finish))
			v = finish + 1
		end
		return table.concat(list)
	end

	local function isRichText(instance, key: string) -- 1 equivalent call inferred from this helper
		if key ~= "Text" then
			return false
		end
		local success, result = pcall(function()
			return instance.RichText
		end)
		return success and result == true
	end

	local function sanitizeProperty(instance, key: string)
		local entry = object2[instance]
		local v = entry and entry[key]
		if v == nil or v.applying then
			return
		end

		local success, result = pcall(function()
			return instance[key]
		end)
		if not success or type(result) ~= "string" then
			return
		end

		local v2 = result
		if result == v.lastApplied and v.lastSource ~= nil then
			v2 = v.lastSource
		else
			v.lastSource = result
		end

		local lastApplied = v.replacement
		if not lastApplied then
			if isRichText(instance, key) then -- inferred equivalent call
				lastApplied = anonymizeRichText(v2)
			else
				lastApplied = anonymizeText(v2)
			end
		end
		if lastApplied == result then
			return
		end

		v.applying = true
		local success2 = pcall(function()
			instance[key] = lastApplied
		end)
		v.applying = false
		if success2 then
			v.lastApplied = lastApplied
		elseif not v.writeFailureWarned then
			v.writeFailureWarned = true
			local name = if typeof(instance) == "Instance" then instance.ClassName else typeof(instance)
			local text = "write-failed property=" .. key .. " instanceType=" .. name
			warn("[PLAYBACKANON] " .. text)
			if dict == dict2 then
				currentText = text
			end
		end
	end

	local function trackConnection(connection, key) -- 4 equivalent calls inferred from this helper
		set2[connection] = true
		if key ~= nil then
			local v = object3[key]
			if v == nil then
				v = {}
				object3[key] = v
			end
			v[connection] = true
		end
	end

	local function unwatchInstance(key) -- 1 equivalent call inferred from this helper
		object2[key] = nil

		object[key] = nil
		local entry = object3[key]
		if entry == nil then
			return
		end
		object3[key] = nil
		for connection in entry do
			connection:Disconnect()
			set2[connection] = nil
		end
	end

	local function ensureInstanceCleanup(instance)
		if typeof(instance) ~= "Instance" or object3[instance] ~= nil then
			return
		end

		object3[instance] = {}
		trackConnection(instance.AncestryChanged:Connect(function() -- inferred equivalent call
			local found = false
			for _, ancestor in roots do
				if instance == ancestor or instance:IsDescendantOf(ancestor) then
					found = true
					break
				end
			end
			if not found then
				unwatchInstance(instance) -- inferred equivalent call
			end
		end), instance)
	end

	local function watchProperty(instance, propertyName: string, onChanged, replacement: string?)
		local v = object2[instance]
		if v == nil then
			v = {}
			object2[instance] = v
		end
		local entry = v[propertyName]
		if entry ~= nil then
			if replacement ~= nil then
				entry.replacement = replacement
			end
			if onChanged ~= nil then
				entry.onChanged = onChanged
				onChanged()
			elseif replacement ~= nil then
				sanitizeProperty(instance, propertyName)
			end
			return
		end

		v[propertyName] = {
			applying = false,
			lastSource = nil,
			lastApplied = nil,
			onChanged = onChanged,
			replacement = replacement,
			writeFailureWarned = false,
		}
		ensureInstanceCleanup(instance)
		local success, result = pcall(function()
			return instance:GetPropertyChangedSignal(propertyName)
		end)
		if success then
			trackConnection(result:Connect(function() -- inferred equivalent call
				local entry = object2[instance]
				local v = entry and entry[propertyName]
				if v ~= nil and v.onChanged ~= nil then
					v.onChanged()
				else
					sanitizeProperty(instance, propertyName)
				end
			end), instance)
		end

		if onChanged ~= nil then
			onChanged()
		else
			sanitizeProperty(instance, propertyName)
		end
	end

	local function fn2()
		local list = {}
		for instance, v in pairs(object2) do
			for property in pairs(v) do
				table.insert(list, { instance = instance, property = property })
			end
		end
		for _, item in list do
			sanitizeProperty(item.instance, item.property)
		end
	end

	local function scheduleSanitizeAll() -- 2 equivalent calls inferred from this helper
		if debounce then
			return
		end
		debounce = true
		task.defer(function()
			if not debounce then
				return
			end
			debounce = false
			if not flag then
				fn2()
			end
		end)
	end

	local function rememberName(text, p: string): boolean
		if type(text) ~= "string" or text == "" or text == p or dict2[text] ~= nil then
			return false
		end
		if set[string.lower(text)] then
			return false
		end
		dict2[text] = p
		table.insert(texts, text)
		table.sort(texts, function(a, b)
			return #a > #b
		end)
		return true
	end

	local function watchIdentityProperty(instance, propertyName: string, text: string) -- 5 equivalent calls inferred from this helper
		local function rememberAndSanitize()
			local entry = object2[instance]
			local v = entry and entry[propertyName]
			if v == nil or v.applying then
				return
			end

			local success, result = pcall(function()
				return instance[propertyName]
			end)
			local result2 = false
			if success and result ~= v.lastApplied then
				result2 = rememberName(result, text)
			end
			sanitizeProperty(instance, propertyName)
			if result2 then
				scheduleSanitizeAll() -- inferred equivalent call
			end
		end

		watchProperty(instance, propertyName, rememberAndSanitize, text)
	end

	local function watchVisibleInstance(descendant)
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			watchProperty(descendant, "Text")
		elseif descendant:IsA("StringValue") then
			watchProperty(descendant, "Value")
		elseif descendant:IsA("Humanoid") then
			watchProperty(descendant, "DisplayName")
			watchProperty(descendant, "InternalDisplayName")
			local parent = descendant.Parent
			if parent and parent:IsA("Model") then
				watchProperty(parent, "Name")
			end
		end
	end

	local function watchCharacterIdentity(instance, text: string)
		watchIdentityProperty(instance, "Name", text) -- inferred equivalent call
		if typeof(instance) ~= "Instance" then
			return
		end
		local humanoid = instance:FindFirstChildOfClass("Humanoid")
		if humanoid ~= nil then
			watchIdentityProperty(humanoid, "DisplayName", text) -- inferred equivalent call
			watchIdentityProperty(humanoid, "InternalDisplayName", text) -- inferred equivalent call
		end
	end

	local function watchPlayer(player)
		if object[player] ~= nil then
			return
		end

		local userId = tonumber(player.UserId)
		if type(player.Name) == "string" and player.Name ~= "" then
			nameSet[string.lower(player.Name)] = true
		end
		if type(player.DisplayName) == "string" and player.DisplayName ~= "" then
			nameSet[string.lower(player.DisplayName)] = true
		end
		local text = if userId ~= nil and userId > 0 then textsByUserId[userId] else nil
		local text2

		if text ~= nil then
			text2 = text
		else
			repeat
				text2 = "Player" .. tostring(count)
				count += 1
			until not nameSet[string.lower(text2)]
			if userId ~= nil and userId > 0 then
				textsByUserId[userId] = text2
			end
		end
		object[player] = text2
		set[string.lower(text2)] = true
		rememberName(player.Name, text2)
		rememberName(player.DisplayName, text2)

		watchIdentityProperty(player, "Name", text2) -- inferred equivalent call
		watchIdentityProperty(player, "DisplayName", text2) -- inferred equivalent call
		local character = player.Character
		if character then
			watchCharacterIdentity(character, text2)
		end

		local success, result = pcall(function()
			return player.CharacterAdded
		end)
		if success and result then
			trackConnection(result:Connect(function(instance) -- inferred equivalent call
				watchCharacterIdentity(instance, text2)
			end), player)
		end
		scheduleSanitizeAll() -- inferred equivalent call
	end

	table.sort(players, function(a, b): boolean
		local userId = tonumber(a.UserId) or 0
		local userId2 = tonumber(b.UserId) or 0
		if userId == userId2 then
			return tostring(a.Name) < tostring(b.Name)
		end
		return userId < userId2
	end)
	for _, player in players do
		watchPlayer(player)
	end
	for _, root in roots do
		for _, descendant in root:GetDescendants() do
			watchVisibleInstance(descendant)
		end
		trackConnection(root.DescendantAdded:Connect(watchVisibleInstance)) -- inferred equivalent call
	end
	table.insert(list, fn(watchPlayer))

	fn2()
	debounce = false
	print("[PLAYBACKANON] enabled source=lua")

	return function()
		flag = true
		debounce = false
		for connection in set2 do
			connection:Disconnect()
		end
		for _, item in list do
			item()
		end
		if dict == dict2 then
			dict = {}
			currentText = nil
		end
	end
end

return PlaybackAnonymizer