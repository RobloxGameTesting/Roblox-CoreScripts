local PlusUpsell = {}

PlusUpsell.GrantChecks = 5
PlusUpsell.GrantCheckSeconds = 1

function PlusUpsell.isSubscriber(data): boolean?
	local response = data.request("access-management/v1/feature-access?featureNames=IsRobloxPlusSubscribed&namespace=subscriptions/PlusSubscription")
	local responseBody = if typeof(response) == "table" then response.responseBody else nil
	local features = if typeof(responseBody) == "table" then responseBody.features else nil
	if typeof(features) ~= "table" or typeof(features[1]) ~= "table" then
		return nil
	end
	return features[1].access == "Granted"
end

function PlusUpsell.open(data, p: number, p2: string, data2)
	local flag = false
	local flag2 = false
	local function closed(flag3: boolean) -- 3 equivalent calls inferred from this helper
		if not flag then
			flag = true
			data2.onClosed(flag3)
		end
	end
	local function granted() -- 3 equivalent calls inferred from this helper
		flag = true
		if not flag2 then
			flag2 = true
			data.count("subscribed", p2)
			data2.onSubscribed()
		end
	end

	local function grantChecksEnded() -- 2 equivalent calls inferred from this helper
		if not flag2 and data2.onGrantChecksEnded then
			data2.onGrantChecksEnded()
		end
	end
	local function askOnce() -- 2 equivalent calls inferred from this helper
		data.spawn(function()
			if PlusUpsell.isSubscriber(data) == true then
				granted() -- inferred equivalent call
			else
				grantChecksEnded() -- inferred equivalent call
			end
		end)
	end

	local success, result = pcall(data.openUpsell, p, function(kind: string)
		if flag then
			return
		end
		if kind == "Succeeded" then
			granted() -- inferred equivalent call
		elseif kind == "Dismissed" then
			closed(false) -- inferred equivalent call
		elseif kind == "Attempted" then
			closed(true) -- inferred equivalent call

			data.spawn(function()
				for _ = 1, PlusUpsell.GrantChecks do
					data.wait(PlusUpsell.GrantCheckSeconds)
					if flag2 then
						return
					end
					if PlusUpsell.isSubscriber(data) == true then
						granted() -- inferred equivalent call
						return
					end
				end
				grantChecksEnded() -- inferred equivalent call
			end)
		else
			data.countUnexpected(kind)
			closed(true) -- inferred equivalent call
			askOnce() -- inferred equivalent call
		end
	end)
	if not success then
		data.countUnexpected("open_failed")
		return nil
	end

	return function()
		if flag then
			return
		end
		flag = true
		result()
		askOnce() -- inferred equivalent call
	end
end

return PlusUpsell