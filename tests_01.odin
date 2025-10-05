package test

import "core:fmt"
print :: fmt.println

main :: proc() {
    print(majority_element([]int{2,2,1,1,1,2,2}))

    assert(majority_element({2,2,1,1,1,2,2}) == 2)
    assert(majority_element({2,2,8,8,1,8,8}) == 8)
    assert(majority_element({3,3,4}) == 3)
    assert(majority_element({1,1,1,2,2}) == 1)
    assert(majority_element({5,5,5,5,5,5}) == 5)
    assert(majority_element({9,9,9,1,2,3,9}) == 9)
    assert(majority_element({7,7,7,8,8,7,8,7}) == 7)
    assert(majority_element({6,6,6,6,2,2,2}) == 6)
    assert(majority_element({10,10,10,11,11,10}) == 10)
    assert(majority_element({4,4,4,4,4,3,3,3}) == 4)
    assert(majority_element({0,0,0,0,1,1}) == 0)
    assert(majority_element({100,100,200,100,300,100,100}) == 100)

    print("All asserts Passed!")

    free_all(context.temp_allocator)

    // OUTPUT:
    // 2
    // All asserts Passed!
}

majority_element :: proc(l: []int) -> int {
    c := Counter(l)
    res := dict_find_highest_value_and_return_key(c)

    return res
}

// dict_find_highest_value_and_return_key()

// Returns the key with the highest value (i.e., most common) from a map[int]int.
most_common :: proc(m: map[int]int) -> int {
    // Create a dynamic array to hold slices of [key, value] pairs.
    local_array := make([dynamic][]int, context.temp_allocator)

    // Convert each map entry into a 2-element slice and store it in local_array.
    for key, val in m {
        // Allocate a new slice to avoid memory aliasing issues.
        new_slice := make([]int, 2, context.temp_allocator)
        new_slice[0] = key      // First element is the key
        new_slice[1] = val      // Second element is the count/value

        // Append the slice to the local array
        append(&local_array, new_slice)
    }

    // Sort the array of [key, value] slices by value (second element), in descending order.
    sorted_array := sorted_slice_of_slice_of_ints(local_array[:], reverse = true)

    // Return the key (first element) of the most common entry.
    return sorted_array[0][0]
}

/*
sorted_slice_of_slice_of_ints creates a new, sorted slice from an existing
slice of slices. It does not modify the original.

Parameters:
- l: The input slice of slices of integers.
- index_used_to_sort: The index within each inner slice to use for comparison.
- reverse: If true, sorts in descending order; otherwise, sorts in ascending order.
- allocator: The memory allocator to use for creating the new slice. Defaults to
  the temporary allocator, which is useful for short-lived results.
*/
sorted_slice_of_slice_of_ints :: proc(l: [][]int, reverse := false, allocator := context.temp_allocator) -> [][]int {
	// 1. Create a copy of the original slice so we don't modify it.
	// The new slice is created using the provided allocator.
	result := slice.clone(l, allocator)

	// 2. Sort the new slice using `slice.sort_by()` and `reverse`
	// The [1] means it uses the second element to sort.
    if reverse {
        slice.sort_by(result[:], proc(a, b: []int) -> bool {return a[1] > b[1]})
    }   else {
        slice.sort_by(result[:], proc(a, b: []int) -> bool {return a[1] < b[1]})
    }
    
	// 3. Return the newly allocated and sorted slice.
	return result
}
