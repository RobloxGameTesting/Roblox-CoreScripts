local SavedQualityFollower = {}
SavedQualityFollower.__index = SavedQualityFollower

function SavedQualityFollower.new(enabler, slider)
	return setmetatable({
		_enabler = enabler,
		_slider = slider,
		_isShowing = false,
		_showCount = 0,
	}, SavedQualityFollower)
end

function SavedQualityFollower:isShowing()
	return self._isShowing
end

function SavedQualityFollower:show(savedQualitySetting)
	local isAutomatic = savedQualitySetting == Enum.SavedQualitySetting.Automatic
	local selectionIndex = if isAutomatic then 1 else 2
	local flag = self._enabler:GetSelectedIndex() ~= selectionIndex
	local flag2 = not isAutomatic and self._slider:GetValue() ~= savedQualitySetting.Value

	if not flag and not flag2 then
		return
	end
	self._isShowing = true
	self._showCount += 1
	local showCount = self._showCount
	if flag then
		self._enabler:SetSelectionIndex(selectionIndex)
	end
	if flag2 then
		self._slider:SetValue(savedQualitySetting.Value)
	end

	task.defer(function()
		if self._showCount == showCount then
			self._isShowing = false
		end
	end)
end

return SavedQualityFollower