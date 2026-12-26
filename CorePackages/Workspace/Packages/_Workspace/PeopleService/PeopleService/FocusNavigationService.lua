local GuiService = game:GetService("GuiService")

local parent = script.Parent

local PeopleListStore = require(parent.PeopleListStore)
local PeopleUtility = require(parent.PeopleUtility)
local SettingsHubService = require(parent.Integration.SettingsHubService)

local function createFocusNavigationService()
	local guiObjects = {}
	local keys = {}
	local dict = {}
	local dict2 = {}
	local dict3 = {}
	local selectedCoreObjectChangedConnection
	local currentSelectedCoreObject

	local canvasPosition
	local currentBlockingModalRestoreMode = false

	local function registerFrame(p, key: number)
		dict2[key] = p
	end

	local function unregisterFrame(key: number)
		dict2[key] = nil
	end

	local function registerScrollCallback(key: number, callback)
		dict3[key] = callback
	end

	local function unregisterScrollCallback(key: number)
		dict3[key] = nil
	end

	local function saveScrollPosition()
		local hubRef = SettingsHubService.hubRef()
		if hubRef and hubRef.PageView then
			canvasPosition = hubRef.PageView.CanvasPosition
		end
	end

	local function restoreScrollPosition() -- 1 equivalent call inferred from this helper
		if canvasPosition then
			local hubRef = SettingsHubService.hubRef()
			if hubRef and hubRef.PageView then
				hubRef.PageView.CanvasPosition = canvasPosition
				canvasPosition = nil
				currentBlockingModalRestoreMode = false
			end
		end
	end

	local function getFirstPersonButton()
		local firstPersonButton
		local minValue = math.huge

		for k, guiObject in pairs(guiObjects) do
			if k == -1 then
				continue
			end

			local entry = dict[k]
			if entry < minValue then
				local foundGuiObject
				local layoutOrder = math.huge

				for _, guiObject2 in pairs(guiObject) do
					if guiObject2.LayoutOrder and layoutOrder > guiObject2.LayoutOrder then
						layoutOrder = guiObject2.LayoutOrder
						foundGuiObject = guiObject2
					end
				end

				if foundGuiObject then
					minValue = entry
					firstPersonButton = foundGuiObject
				end
			end
		end

		return firstPersonButton
	end

	local function handleSelectionChange()
		local selectedCoreObject = GuiService.SelectedCoreObject

		if currentSelectedCoreObject and selectedCoreObject then
			local key = keys[currentSelectedCoreObject]
			local key2 = keys[selectedCoreObject]

			if key and key < 0 and key2 and key2 >= 0 then
				local firstPersonButton = getFirstPersonButton()
				if firstPersonButton then
					task.defer(function()
						GuiService.SelectedCoreObject = firstPersonButton
					end)
				end
			end
		end

		if selectedCoreObject then
			local key = keys[selectedCoreObject]
			if key then
				if currentBlockingModalRestoreMode and canvasPosition then
					restoreScrollPosition() -- inferred equivalent call
					return
				end

				local fn = dict3[key]
				if fn then
					fn()
				else
					local entry = dict2[key]
					if entry then
						local hubRef = SettingsHubService.hubRef()
						if hubRef then
							task.defer(function()
								hubRef:ScrollToFrame(entry, true)
							end)
						end
					end
				end
			end
		end

		currentSelectedCoreObject = selectedCoreObject
	end

	local function initializeSelectionListener() -- 1 equivalent call inferred from this helper
		if not selectedCoreObjectChangedConnection then
			selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(handleSelectionChange)
		end
	end

	local function disconnectSelectionListener() -- 1 equivalent call inferred from this helper
		if selectedCoreObjectChangedConnection then
			selectedCoreObjectChangedConnection:Disconnect()
			selectedCoreObjectChangedConnection = nil
		end
	end

	local function registerButtonRow(key: number, list, p: number)
		if not guiObjects[key] then
			guiObjects[key] = {}
		end

		dict[key] = p

		for _, item in ipairs(list) do
			local name = item.Name

			guiObjects[key][name] = item
			keys[item] = key
		end
		initializeSelectionListener() -- inferred equivalent call
	end

	local function unregisterButtonRow(key: number)
		local guiObject = guiObjects[key]
		if guiObject then
			for _, key2 in pairs(guiObject) do
				keys[key2] = nil
			end
		end
		guiObjects[key] = nil
		dict[key] = nil

		dict3[key] = nil

		if not next(guiObjects) then
			disconnectSelectionListener() -- inferred equivalent call
		end
	end

	local function getFocusedPersonInfo() -- 1 equivalent call inferred from this helper
		local selectedCoreObject = GuiService.SelectedCoreObject

		if selectedCoreObject then
			local key = keys[selectedCoreObject]
			local name = selectedCoreObject.Name

			if key and name then
				return key, name
			end
		end

		return nil, nil
	end

	local function findButtonForUser(key: number, name: string)
		local guiObject = guiObjects[key]
		if not guiObject then
			return nil
		end

		local guiObject2 = guiObject[name]
		if guiObject2 then
			return guiObject2
		end

		local foundGuiObject
		for _, guiObject3 in pairs(guiObject) do
			if not foundGuiObject or guiObject3.LayoutOrder < foundGuiObject.LayoutOrder then
				foundGuiObject = guiObject3
			end
		end

		return foundGuiObject
	end

	local function findNearestPerson(userId: number, list) -- 1 equivalent call inferred from this helper
		if #list == 0 then
			return nil
		end

		local entry = dict[userId]
		if not entry then
			return list[1].UserId
		end

		if list[entry] then
			return list[entry].UserId
		end

		if entry > 1 and list[entry - 1] then
			return list[entry - 1].UserId
		end

		return list[1].UserId
	end

	local function handlePersonRemoved(userId: number)
		local list = PeopleListStore.people(false)
		for _, item in ipairs(list) do
			if item.UserId == userId then
				return
			end
		end
		local focusedPersonInfo, name = getFocusedPersonInfo() -- inferred equivalent call
		if focusedPersonInfo ~= userId or not name then
			return
		end
		local nearestPerson = findNearestPerson(userId, list) -- inferred equivalent call
		if nearestPerson and guiObjects[nearestPerson] then
			local button = findButtonForUser(nearestPerson, name)
			if button then
				task.defer(function()
					GuiService.SelectedCoreObject = button
				end)
				return
			end
		end

		for k, _ in pairs(guiObjects) do
			if k ~= userId then
				local button = findButtonForUser(k, name)
				if button then
					task.defer(function()
						GuiService.SelectedCoreObject = button
					end)
					return
				end
			end
		end
	end

	local function hasSelectablePlatformButton(p: number?)
		if not p then
			return false
		end

		local platformName = PeopleListStore.getPlatformName(p)
		local platformProfileId = PeopleListStore.getPlatformProfileId(p)

		local text = platformName(false)
		local result = platformProfileId(false)

		local flag = type(text) == "string" and string.len(text) > 0
		local canShowPlatformProfile = PeopleUtility.canShowPlatformProfile(result or "")

		return flag and canShowPlatformProfile
	end

	local function setBlockingModalRestoreMode(blockingModalRestoreMode: boolean)
		currentBlockingModalRestoreMode = blockingModalRestoreMode
	end

	return {
		registerButtonRow = registerButtonRow,
		unregisterButtonRow = unregisterButtonRow,
		registerFrame = registerFrame,
		unregisterFrame = unregisterFrame,
		registerScrollCallback = registerScrollCallback,
		unregisterScrollCallback = unregisterScrollCallback,
		handlePersonRemoved = handlePersonRemoved,
		hasSelectablePlatformButton = hasSelectablePlatformButton,
		saveScrollPosition = saveScrollPosition,
		setBlockingModalRestoreMode = setBlockingModalRestoreMode,
		getFirstPersonButton = getFirstPersonButton,
	}
end

return createFocusNavigationService()