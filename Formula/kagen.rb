class Kagen < Formula
  desc "Communication-free Massively Distributed Graph Generators"
  homepage "https://github.com/KarlsruheGraphGeneration/KaGen"
  url "https://github.com/KarlsruheGraphGeneration/KaGen/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "3037beb7a3add746921a737a3b7ecc5bdcd6e476a5956f4f8e08116f93142905"
  license "BSD-2-Clause"

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "cgal"
  depends_on "gmp"
  depends_on "mpfr"
  depends_on "open-mpi"

  on_linux do
    depends_on "gcc"
  end

  # Bundled submodules (not included in GitHub release tarballs)
  resource "libmorton" do
    url "https://github.com/Forceflow/libmorton/archive/6d22725504388864751603424060ab1eef1ab8a4.tar.gz"
    sha256 "f5966fac195a867dfc429ccdf9662ac2e0dc9a684bf6a25dece259557d26e051"
  end

  resource "xxHash" do
    url "https://github.com/Cyan4973/xxHash/archive/6f9771f2c014a703f151ac646d5f8074b6236c84.tar.gz"
    sha256 "3d5daf53acde48ef965372d296e414ecb2165f1e961e92dc88fba239f77beb45"
  end

  def install
    if OS.linux?
      # Homebrew shim may pick a system gcc without matching g++;
      # force Homebrew's own GCC to ensure both C and C++ compilers exist
      gcc = Formula["gcc"]
      gcc_ver = gcc.version.major
      ENV["CC"] = gcc.opt_bin/"gcc-#{gcc_ver}"
      ENV["CXX"] = gcc.opt_bin/"g++-#{gcc_ver}"
    end

    (buildpath/"extlib/libmorton").install resource("libmorton")
    (buildpath/"extlib/xxHash").install resource("xxHash")

    system "cmake", "-S", ".", "-B", "build",
                    *std_cmake_args,
                    "-DKAGEN_USE_CGAL=ON",
                    "-DKAGEN_USE_SPARSEHASH=OFF",
                    "-DKAGEN_USE_XXHASH=ON",
                    "-DKAGEN_BUILD_APPS=ON",
                    "-DKAGEN_BUILD_TESTS=OFF",
                    "-DKAGEN_BUILD_EXAMPLES=OFF"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"KaGen", "--help"
  end
end
