PROJECT_ROOT = $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

CXXFLAGS += -g

PROGRAMS = madsimui madtestb madtestc
#PROGRAMS = madsimui madtestc

all: $(PROGRAMS)

madsimui: madsimui.o
	$(CXX) $(LDFLAGS) -o $@ $^

madtestb: madtestb.o
	$(CXX) $(LDFLAGS) -o $@ $^ -laio

madtestc: madtestc.o
	$(CXX) $(LDFLAGS) -o $@ $^ -laio

madtestb.o madtestc.o: madtest.cpp

%.o: $(PROJECT_ROOT)%.cpp
	$(CXX) -c $(CXXFLAGS) $(CPPFLAGS) -o $@ $<

clean:
	rm -f $(PROGRAMS) *.o

