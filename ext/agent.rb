# frozen_string_literal: true

# DO NOT EDIT
# This is a generated file by the `rake publish` family of tasks in the
# appsignal-agent repository.
# Modifications to this file will be overwritten with the next agent release.

APPSIGNAL_AGENT_CONFIG = {
  "version" => "0.37.7",
  "mirrors" => [
    "https://d135dj0rjqvssy.cloudfront.net",
    "https://appsignal-agent-releases.global.ssl.fastly.net"
  ],
  "triples" => {
    "x86_64-darwin" => {
      "static" => {
        "checksum" => "ac8ea052e6263e1944d3ef864564de822edcf6a9705580cf8cefc5094a15cb59",
        "filename" => "appsignal-x86_64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "93c5d8d878431966a0ea72cb3863e0dd077c054b664890e6e0cd7181cd8c7743",
        "filename" => "appsignal-x86_64-darwin-all-dynamic.tar.gz"
      }
    },
    "universal-darwin" => {
      "static" => {
        "checksum" => "ac8ea052e6263e1944d3ef864564de822edcf6a9705580cf8cefc5094a15cb59",
        "filename" => "appsignal-x86_64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "93c5d8d878431966a0ea72cb3863e0dd077c054b664890e6e0cd7181cd8c7743",
        "filename" => "appsignal-x86_64-darwin-all-dynamic.tar.gz"
      }
    },
    "aarch64-darwin" => {
      "static" => {
        "checksum" => "f29c12c3138fe4e283f9d937b0aadc2a059ebcb6209605c5f27620ed2a144051",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "0dbcbbe06fd8596d3f769b9b065b6aac3dee011f45f1788de9f747d01139f667",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "arm64-darwin" => {
      "static" => {
        "checksum" => "f29c12c3138fe4e283f9d937b0aadc2a059ebcb6209605c5f27620ed2a144051",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "0dbcbbe06fd8596d3f769b9b065b6aac3dee011f45f1788de9f747d01139f667",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "arm-darwin" => {
      "static" => {
        "checksum" => "f29c12c3138fe4e283f9d937b0aadc2a059ebcb6209605c5f27620ed2a144051",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "0dbcbbe06fd8596d3f769b9b065b6aac3dee011f45f1788de9f747d01139f667",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "aarch64-linux" => {
      "static" => {
        "checksum" => "a28a2d5eec9d9786b2401f071a4e997288e86765a4a454a4ce554bd3f39fb968",
        "filename" => "appsignal-aarch64-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "fb46ef27b07064a36657d4841f82d661d79d692f71cb1da07e6023d9137e3611",
        "filename" => "appsignal-aarch64-linux-all-dynamic.tar.gz"
      }
    },
    "i686-linux" => {
      "static" => {
        "checksum" => "7550564462dc80783536ec3ed4085eb83f8dfbe781daf21426153495cc8edda0",
        "filename" => "appsignal-i686-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "5fb1901838d259ab6de868e79cc45bd3c37e005c5602f7d5da71ef43dda6c3f6",
        "filename" => "appsignal-i686-linux-all-dynamic.tar.gz"
      }
    },
    "x86-linux" => {
      "static" => {
        "checksum" => "7550564462dc80783536ec3ed4085eb83f8dfbe781daf21426153495cc8edda0",
        "filename" => "appsignal-i686-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "5fb1901838d259ab6de868e79cc45bd3c37e005c5602f7d5da71ef43dda6c3f6",
        "filename" => "appsignal-i686-linux-all-dynamic.tar.gz"
      }
    },
    "x86_64-linux" => {
      "static" => {
        "checksum" => "46c28116d6cc3029cd6e12ae283ed24ed69cb3c72bb0b9f760bf10db9c846809",
        "filename" => "appsignal-x86_64-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "3e709a5c7de33547df4a7912e0e4b2e8f5d1f31ffce796cd1c65d569331352c3",
        "filename" => "appsignal-x86_64-linux-all-dynamic.tar.gz"
      }
    },
    "x86_64-linux-musl" => {
      "static" => {
        "checksum" => "8345d4f2e6e623a55fb203d7b84b66d6edba04c95de9bd18fb041838d612d2b6",
        "filename" => "appsignal-x86_64-linux-musl-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "407a9101740f716cde79564577e13456fbf1b4c60bcda8fd9f2e1b36aea9d8cb",
        "filename" => "appsignal-x86_64-linux-musl-all-dynamic.tar.gz"
      }
    },
    "aarch64-linux-musl" => {
      "static" => {
        "checksum" => "0a5759c3cd1e0e52646373d7d0d0d4b98a98fc58f4d84840dc0f0f305bae194d",
        "filename" => "appsignal-aarch64-linux-musl-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "7e1e81ec585177f424d9f469d5ca87f9cd8ff4951ee90e5800b593e0fe247247",
        "filename" => "appsignal-aarch64-linux-musl-all-dynamic.tar.gz"
      }
    },
    "x86_64-freebsd" => {
      "static" => {
        "checksum" => "85eb3d3b09959bd1d5ae4b08bada0a06016291c1c90cdf49c1669406eaacbe4f",
        "filename" => "appsignal-x86_64-freebsd-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "b036e8095bdd37750fe9936aa2964b280d6683760e5b392ae32d558475714b41",
        "filename" => "appsignal-x86_64-freebsd-all-dynamic.tar.gz"
      }
    },
    "amd64-freebsd" => {
      "static" => {
        "checksum" => "85eb3d3b09959bd1d5ae4b08bada0a06016291c1c90cdf49c1669406eaacbe4f",
        "filename" => "appsignal-x86_64-freebsd-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "b036e8095bdd37750fe9936aa2964b280d6683760e5b392ae32d558475714b41",
        "filename" => "appsignal-x86_64-freebsd-all-dynamic.tar.gz"
      }
    }
  }
}.freeze
