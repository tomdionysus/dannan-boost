//
// Dannan Boost - Boost for the Stack
//
// Copyright (C) 2026 Tom Cully <mail@tomcully.com>
// Licensed under the GNU GPLv3 - see <https://www.gnu.org/licenses/gpl-3.0.html>
//
// What the stack takes from Boost, each used once from the packaged headers:
// Asio's io context, Beast's HTTP parser, Boost.JSON compiled from its source
// in this one unit (as libdannan compiles it), and Boost.MQTT5's client type.
// It exits 0 when every one behaves, and says which did not otherwise.

#include <boost/asio.hpp>
#include <boost/beast/core.hpp>
#include <boost/beast/http.hpp>
#include <boost/json.hpp>
#include <boost/json/src.hpp>
#include <boost/mqtt5/mqtt_client.hpp>
#include <boost/version.hpp>
#include <cstdio>
#include <string>

static_assert(BOOST_VERSION == EXPECTED_BOOST_VERSION, "the headers are not the packaged version");

namespace {

int failures = 0;

void expect(bool ok, const char* what) {
  if (!ok) {
    std::fprintf(stderr, "consumer: %s\n", what);
    ++failures;
  }
}

}  // namespace

int main() {
  boost::asio::io_context io;
  bool posted = false;
  boost::asio::post(io, [&] { posted = true; });
  io.run();
  expect(posted, "asio: a posted handler did not run");

  namespace http = boost::beast::http;
  const std::string wire = "HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\nhello";
  http::response_parser<http::string_body> parser;
  parser.eager(true);  // header and body from the one buffer
  boost::beast::error_code ec;
  parser.put(boost::asio::buffer(wire), ec);
  expect(!ec && parser.is_done(), "beast: the response did not parse");
  expect(parser.get().body() == "hello", "beast: the body is not the one sent");

  const auto value = boost::json::parse(R"({"stack":["dannan","dagda"],"boost":1.92})");
  expect(value.at("stack").as_array().size() == 2, "json: the array did not parse");
  expect(boost::json::parse(boost::json::serialize(value)) == value, "json: a round trip changed the value");

  boost::asio::io_context mqtt_io;
  boost::mqtt5::mqtt_client<boost::asio::ip::tcp::socket> client(mqtt_io);
  client.brokers("localhost", 1883).credentials("dannan-boost-consumer");

  if (failures == 0) {
    std::printf("consumer: Boost %d.%d.%d headers, asio, beast, json and mqtt5 good\n", BOOST_VERSION / 100000, BOOST_VERSION / 100 % 1000,
                BOOST_VERSION % 100);
  }
  return failures == 0 ? 0 : 1;
}
