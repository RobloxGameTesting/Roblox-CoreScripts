local function getAttachment(instance, childNames): Instance?
	for _, childName in pairs(childNames) do
		local attachment = instance:FindFirstChild(childName)
		if attachment then
			if attachment:IsA("Attachment") then
				return attachment
			end
			return attachment
		end
	end

	return nil
end

return getAttachment