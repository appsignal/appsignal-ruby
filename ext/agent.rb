# frozen_string_literal: true

# DO NOT EDIT
# This is a generated file by the `rake publish` family of tasks in the
# appsignal-agent repository.
# Modifications to this file will be overwritten with the next agent release.

APPSIGNAL_AGENT_CONFIG = {
  "version" => "0.37.9",
  "mirrors" => [
    "https://d135dj0rjqvssy.cloudfront.net",
    "https://appsignal-agent-releases.global.ssl.fastly.net"
  ],
  "triples" => {
    "x86_64-darwin" => {
      "static" => {
        "checksum" => "768cb44a0604a4e37524f8ec6b33afe45e3c62e604e80fc0bf6cc2924c32e61a",
        "filename" => "appsignal-x86_64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "fc4acc960b771bf487c758c99427bbe32749122548ff02c19a96c7e8a405938e",
        "filename" => "appsignal-x86_64-darwin-all-dynamic.tar.gz"
      }
    },
    "universal-darwin" => {
      "static" => {
        "checksum" => "768cb44a0604a4e37524f8ec6b33afe45e3c62e604e80fc0bf6cc2924c32e61a",
        "filename" => "appsignal-x86_64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "fc4acc960b771bf487c758c99427bbe32749122548ff02c19a96c7e8a405938e",
        "filename" => "appsignal-x86_64-darwin-all-dynamic.tar.gz"
      }
    },
    "aarch64-darwin" => {
      "static" => {
        "checksum" => "f0bcfaa630d33b51c76bb3cf7bba16df487d6098ae90bcc230ca3fadc9b597a9",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "392a2eb2d01c419aaf3dcf289da1fdb0682c9fd892bed1509d5a81a930411efc",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "arm64-darwin" => {
      "static" => {
        "checksum" => "f0bcfaa630d33b51c76bb3cf7bba16df487d6098ae90bcc230ca3fadc9b597a9",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "392a2eb2d01c419aaf3dcf289da1fdb0682c9fd892bed1509d5a81a930411efc",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "arm-darwin" => {
      "static" => {
        "checksum" => "f0bcfaa630d33b51c76bb3cf7bba16df487d6098ae90bcc230ca3fadc9b597a9",
        "filename" => "appsignal-aarch64-darwin-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "392a2eb2d01c419aaf3dcf289da1fdb0682c9fd892bed1509d5a81a930411efc",
        "filename" => "appsignal-aarch64-darwin-all-dynamic.tar.gz"
      }
    },
    "aarch64-linux" => {
      "static" => {
        "checksum" => "6046d9e13b3a806367b9b1c52c2ae5abf3239053974465fcd841dce22e658eb4",
        "filename" => "appsignal-aarch64-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "eaf6d23856286c2accbb58f72a9763323c74761a969c2a1ecd031f77149f4986",
        "filename" => "appsignal-aarch64-linux-all-dynamic.tar.gz"
      }
    },
    "i686-linux" => {
      "static" => {
        "checksum" => "139302874aae62d32119bbde870e7edecd56569e16ae8ed5f33138c629f2de29",
        "filename" => "appsignal-i686-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "c3d396d463afe2ad41c74d59b0991fe28edc5e26f104ff9b4ce01b61702b289f",
        "filename" => "appsignal-i686-linux-all-dynamic.tar.gz"
      }
    },
    "x86-linux" => {
      "static" => {
        "checksum" => "139302874aae62d32119bbde870e7edecd56569e16ae8ed5f33138c629f2de29",
        "filename" => "appsignal-i686-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "c3d396d463afe2ad41c74d59b0991fe28edc5e26f104ff9b4ce01b61702b289f",
        "filename" => "appsignal-i686-linux-all-dynamic.tar.gz"
      }
    },
    "x86_64-linux" => {
      "static" => {
        "checksum" => "b74444fd0d6bb6ad13352555dfc7e4dce5a1e75a714027777f134d8bfa8aecb3",
        "filename" => "appsignal-x86_64-linux-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "a026d444a0ab7b780eaf88308d39e053877d6a38b50ad1531c5ce227be828ca2",
        "filename" => "appsignal-x86_64-linux-all-dynamic.tar.gz"
      }
    },
    "x86_64-linux-musl" => {
      "static" => {
        "checksum" => "6d60230baef74e1a661eb390dabbc840613a8c8fb558c17654c1104e30172c8e",
        "filename" => "appsignal-x86_64-linux-musl-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "b1398141176a3675c44bfff6f169fe778b9ac1e2c1036804d6bcdd5be1703e11",
        "filename" => "appsignal-x86_64-linux-musl-all-dynamic.tar.gz"
      }
    },
    "aarch64-linux-musl" => {
      "static" => {
        "checksum" => "b6f1306832b2c0b29e3cc34d3a673b52295556f90ea02e840fe980d6c1cc9377",
        "filename" => "appsignal-aarch64-linux-musl-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "9efd825e25e4c4f0a5ac7dedf60f9e034545ebae0d56ce590b06f6b61f7b8fd1",
        "filename" => "appsignal-aarch64-linux-musl-all-dynamic.tar.gz"
      }
    },
    "x86_64-freebsd" => {
      "static" => {
        "checksum" => "c75a5a1f801a4791020b531c181a3d9e4edb36bed9a07c855c29ffb58d9c22a6",
        "filename" => "appsignal-x86_64-freebsd-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "9b3c0abd7584c2577f8b70dca0ef3021869f4771862042da4705ff5e065aa116",
        "filename" => "appsignal-x86_64-freebsd-all-dynamic.tar.gz"
      }
    },
    "amd64-freebsd" => {
      "static" => {
        "checksum" => "c75a5a1f801a4791020b531c181a3d9e4edb36bed9a07c855c29ffb58d9c22a6",
        "filename" => "appsignal-x86_64-freebsd-all-static.tar.gz"
      },
      "dynamic" => {
        "checksum" => "9b3c0abd7584c2577f8b70dca0ef3021869f4771862042da4705ff5e065aa116",
        "filename" => "appsignal-x86_64-freebsd-all-dynamic.tar.gz"
      }
    }
  }
}.freeze
