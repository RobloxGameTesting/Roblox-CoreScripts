local Players = game:GetService("Players")

local AimAlignmentProbe = require(script.Parent.AimAlignmentProbe)

local FFlagExperienceStateReplayRecordedViewportEvent = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayRecordedViewportEvent)

local RecordedReticleAlignment = {}

local function translatedPosition(base: UDim2, offset: Vector2): UDim2 -- 1 equivalent call inferred from this helper
	return UDim2.new(
		base.X.Scale,
		base.X.Offset + math.round(offset.X),
		base.Y.Scale,
		base.Y.Offset + math.round(offset.Y)
	)
end

local function isEnabledScreenGuiDescendant(object, ancestor)
	local parent = object.Parent
	while parent ~= nil and parent ~= ancestor do
		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		end
		if parent:IsA("ScreenGui") then
			return parent.Enabled
		end
		if parent:IsA("BillboardGui") or parent:IsA("SurfaceGui") then
			return false
		end
		parent = parent.Parent
	end
	return false
end

local function isWeaponCrosshair(guiObject, ancestor): boolean
	if string.lower(guiObject.Name) ~= "crosshair" then
		return false
	end
	local parent = guiObject.Parent
	while parent ~= nil and parent ~= ancestor do
		if parent.Name == "Mouse" then
			return true
		end
		parent = parent.Parent
	end
	return false
end

local function discover(ancestor, halfDmctRecordedViewportSize: Vector2?, halfViewportSize: Vector2)
	local guiObjects = {}
	local guiObjects2 = {}
	local positionsByGuiObject = {}
	for _, guiObject in ancestor:GetDescendants() do
		if guiObject:IsA("GuiObject") and guiObject.Visible and isEnabledScreenGuiDescendant(guiObject, ancestor) then
			local absoluteSize = guiObject.AbsoluteSize
			local weaponCrosshair = isWeaponCrosshair(guiObject, ancestor)
			local v = if weaponCrosshair then 256 else 128
			if absoluteSize.X > 0 and absoluteSize.Y > 0 and v >= absoluteSize.X and v >= absoluteSize.Y then
				local position = guiObject.AbsolutePosition + absoluteSize / 2
				local flag = halfDmctRecordedViewportSize ~= nil
					and math.abs(position.X - halfDmctRecordedViewportSize.X) <= 8
					and math.abs(position.Y - halfDmctRecordedViewportSize.Y) <= 8
				local flag2 = math.abs(position.X - halfViewportSize.X) <= 128
					and math.abs(position.Y - halfViewportSize.Y) <= 128
				local flag3 = halfDmctRecordedViewportSize ~= nil
					and math.abs(position.X - halfDmctRecordedViewportSize.X) <= 128
					and math.abs(position.Y - halfDmctRecordedViewportSize.Y) <= 128

				local v2 = weaponCrosshair
					and position.X >= 0
					and position.Y >= 0
					and position.X <= halfViewportSize.X * 2
					and position.Y <= halfViewportSize.Y * 2

				if AimAlignmentProbe.isAimName(guiObject.Name) and (flag2 or flag3 or v2) then
					table.insert(guiObjects, guiObject)
					positionsByGuiObject[guiObject] = position
				elseif flag then
					table.insert(guiObjects2, guiObject)
					positionsByGuiObject[guiObject] = position
				end
			end
		end
	end

	local guiObjects3 = if #guiObjects > 0 then guiObjects else guiObjects2
	local guiObjectSet = {}
	for _, guiObject in guiObjects3 do
		guiObjectSet[guiObject] = true
	end
	local guiObjects4 = {}
	for _, guiObject in guiObjects3 do
		local parent = guiObject.Parent
		local found = false
		while parent ~= nil and parent ~= ancestor do
			if guiObjectSet[parent] then
				found = true
				break
			end
			parent = parent.Parent
		end
		if not found then
			table.insert(guiObjects4, guiObject)
		end
	end
	return guiObjects4, #guiObjects > 0, positionsByGuiObject
end

function RecordedReticleAlignment.create(p)
	local list = {}
	local dict = {}
	local count = 0

	local fn = p or function()
		local localPlayer = Players.LocalPlayer
		return localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	end

	local function clear()
		for _, item in list do
			if item.object.Parent ~= nil and item.object.Position == item.applied then
				item.object.Position = item.base
			end
		end
		list = {}
		dict = {}
		count = 0
	end

	local function step(camera, instance, vector2: Vector2?)
		if camera == nil then
			clear()
			return
		end
		local viewportSize = camera.ViewportSize
		local dmctRecordedViewportSize = if instance then instance:GetAttribute("DMCTRecordedViewportSize") else nil
		if typeof(dmctRecordedViewportSize) ~= "Vector2" and camera.GetAttribute then
			dmctRecordedViewportSize = camera:GetAttribute("DMCTRecordedViewportSize")
		end
		if FFlagExperienceStateReplayRecordedViewportEvent then
			dmctRecordedViewportSize = vector2
		end
		if viewportSize.X < 16 or viewportSize.Y < 16 then
			clear()
			return
		end
		local flag = typeof(dmctRecordedViewportSize) == "Vector2"
			and dmctRecordedViewportSize.X >= 16
			and dmctRecordedViewportSize.Y >= 16
		local v = if flag then (viewportSize - dmctRecordedViewportSize) / 2 else Vector2.zero
		local ancestor = fn()
		if ancestor == nil then
			clear()
			return
		end

		count += 1
		local flag2 = false
		for i = #list, 1, -1 do
			local item = list[i]

			if
				not item.object:IsDescendantOf(ancestor)
				or not item.object.Visible
				or not isEnabledScreenGuiDescendant(item.object, ancestor)
			then
				if item.object.Parent ~= nil and item.object.Position == item.applied then
					item.object.Position = item.base
				end
				print("[AIMALIGN] deselecting " .. item.object:GetFullName())
				table.remove(list, i)
				flag2 = true
			end
		end
		if flag2 then
			dict = {}
		end
		if #list == 0 and (flag2 or count % 60 == 1) then
			local result, v2, positionsByGuiObject = discover(
				ancestor,
				if flag then dmctRecordedViewportSize / 2 else nil,
				viewportSize / 2
			)
			local set = {}
			for _, object in result do
				if v2 or dict[object] then
					table.insert(list, {
						object = object,
						base = object.Position,
						applied = object.Position,
						offset = if v2 then viewportSize / 2 - positionsByGuiObject[object] else nil,
					})
					print("[AIMALIGN] centering " .. object:GetFullName())
				else
					set[object] = true
				end
			end
			dict = set
		end

		for _, item in list do
			local position = item.object.Position
			if position ~= item.applied then
				item.base = position
			end
			item.applied = translatedPosition(item.base, item.offset or v) -- inferred equivalent call
			item.object.Position = item.applied
		end
		if count % 300 == 1 and #list > 0 then
			local item = list[1]
			print(
				"[AIMALIGN] active=" .. item.object:GetFullName() .. " applied=" .. tostring(item.applied)
					.. " absolute=" .. tostring(item.object.AbsolutePosition)
			)
		end
	end

	return { step = step, clear = clear }
end

return RecordedReticleAlignment