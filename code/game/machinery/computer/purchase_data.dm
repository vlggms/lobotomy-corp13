/datum/data/purchase_data
	var/equipment_name = "ERROR"
	var/equipment_path = null
	var/cost = 0
	var/catagory = 5 // Defined as CAT_OTHER

/datum/data/purchase_data/New(name, path, cost, catagory) //This is the weirdest code. Instantly create a datum by defining it in the above list.
	src.equipment_name = name
	src.equipment_path = path
	src.cost = cost
	src.catagory = catagory
