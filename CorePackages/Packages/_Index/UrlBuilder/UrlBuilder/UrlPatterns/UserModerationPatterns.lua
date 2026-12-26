return function(p)
	local v = {}

	v.moderationDetail = p.fromString("usermoderation:v1/not-approved")
	v.reactivate = p.fromString("usermoderation:v1/not-approved/reactivate")
	v.reminder = p.fromString("usermoderation:v1/reminder")
	v.dismissIntervention = p.fromString("usermoderation:v1/dismiss-intervention")
	v.accessDetail = p.fromString("usermoderation:v2/not-approved")

	return v
end