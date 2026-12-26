local function findRowRoot(p, ancestor)
	local instance = p
	while instance ~= nil and instance ~= ancestor do
		if instance:GetAttribute("RecycledFeedRowKey") ~= nil then
			return instance
		end
		instance = instance.Parent
	end
	return nil
end

local function isInHiddenRow(p, ancestor): boolean
	local rowRoot = findRowRoot(p, ancestor)
	if rowRoot == nil or ancestor ~= nil and not rowRoot:IsDescendantOf(ancestor) then
		return false
	end

	local parent = rowRoot.Parent
	while parent ~= nil and parent ~= ancestor do
		if parent:IsA("GuiObject") and not parent.Visible then
			return true
		end
		parent = parent.Parent
	end
	return false
end

local function getRowRelativeName(p): string?
	local names = {}
	local instance = p
	while instance ~= nil do
		local recycledFeedRowKey = instance:GetAttribute("RecycledFeedRowKey")
		if recycledFeedRowKey ~= nil then
			return "row|" .. tostring(recycledFeedRowKey) .. "|" .. table.concat(names, ".")
		end
		table.insert(names, 1, instance.Name)
		instance = instance.Parent
	end
	return nil
end

return {
	ROW_KEY_ATTRIBUTE = "RecycledFeedRowKey",
	isInHiddenRow = isInHiddenRow,
	getRowRelativeName = getRowRelativeName,
}