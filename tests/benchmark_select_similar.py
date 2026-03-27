import time

class MockElementId:
    def __init__(self, id_val):
        self.IntegerValue = id_val

class MockElementIdSet:
    def __init__(self):
        self._items = []

    def Insert(self, item):
        self._items.append(item)

    @property
    def Size(self):
        return len(self._items)

# Simulate 100,000 elements
NUM_ELEMENTS = 100000
elements = [MockElementId(i) for i in range(NUM_ELEMENTS)]

def current_implementation():
    similar_ids = MockElementIdSet()
    # Simulate FilteredElementCollector.ToElementIds() returning a list
    floors = elements

    start_time = time.time()
    for fid in floors:
        similar_ids.Insert(fid)
    end_time = time.time()

    return end_time - start_time

def optimized_implementation():
    # Simulate FilteredElementCollector.ToElementIds() returning a list
    floors = elements

    start_time = time.time()
    # Direct assignment simulating bypassing the loop
    # In reality, we pass 'floors' (ICollection) directly to SetElementIds
    similar_ids = floors
    end_time = time.time()

    return end_time - start_time

if __name__ == "__main__":
    print(f"Benchmarking with {NUM_ELEMENTS} elements...")

    baseline = current_implementation()
    print(f"Baseline (Loop & Insert): {baseline:.6f} seconds")

    optimized = optimized_implementation()
    print(f"Optimized (Direct Assign): {optimized:.6f} seconds")

    if baseline > 0:
        improvement = (baseline - optimized) / baseline * 100
        print(f"Improvement: {improvement:.2f}%")
    else:
        print("Baseline too fast to measure improvement.")
