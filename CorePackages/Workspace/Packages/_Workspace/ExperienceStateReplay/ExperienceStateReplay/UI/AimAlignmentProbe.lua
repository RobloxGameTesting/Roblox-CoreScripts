local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")

local FFlagExperienceStateReplayRecordedViewportEvent = require(script.Parent.Parent.Flags.FFlagExperienceStateReplayRecordedViewportEvent)

local AimAlignmentProbe = {}

local function hasSightWord(name: string)
	local lowerName = string.lower(name)
	local v = 1
	while true do
		local start, finish = string.find(lowerName, "sight", v, true)
		if start == nil or finish == nil then
			return false
		end
		local text = if start > 1 then string.sub(name, start - 1, start - 1) else ""
		local char = string.sub(name, start, start)
		local text2 = string.sub(name, finish + 1, finish + 1)
		if text2 == "s" then
			text2 = string.sub(name, finish + 2, finish + 2)
		end
		local flag = text == "" or string.match(text, "%l") == nil or char == "S"
		local flag2 = text2 == "" or string.match(text2, "%l") == nil
		if flag and flag2 then
			return true
		end
		v = start + 1
	end
end

function AimAlignmentProbe.isAimName(name: string)
	local lowerName = string.lower(name)
	return string.find(lowerName, "crosshair", 1, true) ~= nil
		or string.find(lowerName, "reticle", 1, true) ~= nil
		or hasSightWord(name)
end

function AimAlignmentProbe.offsetFromViewportCenter(vector2: Vector2, size: Vector2, viewportSize: Vector2): Vector2
	return vector2 + size / 2 - viewportSize / 2
end

local function firstHiddenAncestor(guiObject, playerGui)
	local parent = guiObject.Parent
	while parent ~= nil and parent ~= playerGui do
		if parent:IsA("GuiObject") and not parent.Visible then
			return parent
		end
		if parent:IsA("ScreenGui") and not parent.Enabled then
			return parent
		end
		parent = parent.Parent
	end
	return nil
end

function AimAlignmentProbe.sample(camera, instance, vector2: Vector2?)
	if camera == nil then
		return
	end

	local viewportSize = camera.ViewportSize
	if viewportSize.X < 16 or viewportSize.Y < 16 then
		return
	end

	local dmctRecordedViewportSize
	if instance ~= nil then
		dmctRecordedViewportSize = instance:GetAttribute("DMCTRecordedViewportSize")
	end

	if typeof(dmctRecordedViewportSize) ~= "Vector2" and camera.GetAttribute then
		dmctRecordedViewportSize = camera:GetAttribute("DMCTRecordedViewportSize")
	end
	if FFlagExperienceStateReplayRecordedViewportEvent then
		dmctRecordedViewportSize = vector2
	end
	if typeof(dmctRecordedViewportSize) ~= "Vector2" then
		dmctRecordedViewportSize = Vector2.new(0, 0)
	end
	print(
		string.format(
			"[AIMALIGN] renderViewport=%.0fx%.0f recordedViewport=%.0fx%.0f recordedCameraPresent=%s",
			viewportSize.X,
			viewportSize.Y,
			dmctRecordedViewportSize.X,
			dmctRecordedViewportSize.Y,
			tostring(instance ~= nil)
		)
	)
	local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
	print(
		string.format(
			"[AIMALIGN] guiInset topLeft=%s bottomRight=%s",
			tostring(topLeftInset),
			tostring(bottomRightInset)
		)
	)

	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		print("[AIMALIGN] PlayerGui unavailable")
		return
	end

	local count = 0
	local count2 = 0
	local list = {}
	for _, screenGui in playerGui:GetChildren() do
		if screenGui:IsA("ScreenGui") then
			count2 += 1
			if count2 <= 12 then
				print(
					string.format(
						"[AIMALIGN] screenGui=%s enabled=%s ignoreInset=%s",
						screenGui:GetFullName(),
						tostring(screenGui.Enabled),
						tostring(screenGui.IgnoreGuiInset)
					)
				)
			end
		end
	end
	print("[AIMALIGN] screenGuiCount=" .. tostring(count2))
	for _, guiObject in playerGui:GetDescendants() do
		if guiObject:IsA("GuiObject") then
			local success, result, size = pcall(function()
				return guiObject.AbsolutePosition, guiObject.AbsoluteSize
			end)
			if success and result ~= nil and size ~= nil then
				local center = result + size / 2
				local parent = firstHiddenAncestor(guiObject, playerGui)

				if
					guiObject.Visible
					and parent == nil
					and size.X > 0
					and size.Y > 0
					and size.X <= 128
					and size.Y <= 128
					and math.abs(center.X - viewportSize.X / 2) <= 160
					and math.abs(center.Y - viewportSize.Y / 2) <= 100
				then
					table.insert(list, {
						object = guiObject,
						center = center,
						size = size,
						distance = (center - viewportSize / 2).Magnitude,
					})
				end
				local flag = dmctRecordedViewportSize.X > 16
					and dmctRecordedViewportSize.Y > 16
					and size.X > 0
					and size.Y > 0
					and size.X <= 128
					and size.Y <= 128
					and math.abs(center.X - dmctRecordedViewportSize.X / 2) <= 8
					and math.abs(center.Y - dmctRecordedViewportSize.Y / 2) <= 8
				local aimName = AimAlignmentProbe.isAimName(guiObject.Name) or flag
				if aimName then
					count += 1
				end
				if aimName and count <= 12 then
					local offsetFromViewportCenter = AimAlignmentProbe.offsetFromViewportCenter(
						result,
						size,
						viewportSize
					)
					local guiObjectParent = guiObject.Parent
					local text
					if guiObjectParent and guiObjectParent:IsA("GuiObject") then
						text = string.format(
							" pos=%s size=%s",
							tostring(guiObjectParent.AbsolutePosition),
							tostring(guiObjectParent.AbsoluteSize)
						)
					else
						text = ""
					end

					print(
						string.format(
							"[AIMALIGN] candidate=%s nearRecordedCenter=%s visible=%s hiddenAncestor=%s pos=(%.1f,%.1f) size=(%.1f,%.1f) centerOffset=(%.1f,%.1f) authored=%s anchor=%s parent=%s%s",
							guiObject:GetFullName(),
							tostring(flag),
							tostring(guiObject.Visible),
							if parent then parent:GetFullName() else "none",
							result.X,
							result.Y,
							size.X,
							size.Y,
							offsetFromViewportCenter.X,
							offsetFromViewportCenter.Y,
							tostring(guiObject.Position),
							tostring(guiObject.AnchorPoint),
							if guiObjectParent then guiObjectParent:GetFullName() else "nil",
							text
						)
					)
				end
			end
		end
	end
	print("[AIMALIGN] candidateCount=" .. tostring(count))
	table.sort(list, function(a, b)
		return a.distance < b.distance
	end)
	for i = 1, math.min(#list, 12) do
		local item = list[i]
		print(
			string.format(
				"[AIMALIGN] nearCenterVisible=%s class=%s center=(%.1f,%.1f) size=(%.1f,%.1f) parent=%s",
				item.object:GetFullName(),
				item.object.ClassName,
				item.center.X,
				item.center.Y,
				item.size.X,
				item.size.Y,
				item.object.Parent:GetFullName()
			)
		)
	end
end

return AimAlignmentProbe