IMAGE := debian32.sif
DEF   := debian32.def

.PHONY: all build test clean

all: build

build: $(IMAGE)

$(IMAGE): $(DEF)
	apptainer build --fakeroot --arch 386 --force $@ $<

test: $(IMAGE)
	@echo "=== Architecture ==="
	apptainer exec $(IMAGE) dpkg --print-architecture | grep -q i386
	@echo "OK: i386"
	@echo ""
	@echo "=== gcc ==="
	apptainer exec $(IMAGE) gcc --version
	@echo ""
	@echo "=== g++ ==="
	apptainer exec $(IMAGE) g++ --version
	@echo ""
	@echo "=== mold ==="
	apptainer exec $(IMAGE) mold --version
	@echo ""
	@echo "=== Compile test (C) ==="
	apptainer exec $(IMAGE) sh -c 'echo "int main(){return 0;}" | gcc -fuse-ld=mold -x c -o /tmp/test_c - && /tmp/test_c && echo "OK: C compile + mold link + run"'
	@echo ""
	@echo "=== Compile test (C++) ==="
	apptainer exec $(IMAGE) sh -c 'echo "int main(){return 0;}" | g++ -fuse-ld=mold -x c++ -o /tmp/test_cpp - && /tmp/test_cpp && echo "OK: C++ compile + mold link + run"'
	@echo ""
	@echo "All tests passed."

clean:
	rm -f $(IMAGE)
