CXX ?= g++
CXXFLAGS = -O2 -Wall -Wextra -std=c++17

corner_stitching: src/corner_stitching.cpp
	$(CXX) $(CXXFLAGS) $< -o $@

clean:
	rm -f corner_stitching
