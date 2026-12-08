// Command rpcshim is a tiny local reverse proxy that forwards JSON-RPC
// requests to the Gno.land Onyx testnet RPC through this machine's
// HTTP egress proxy (HTTPS_PROXY). gnokey's RPC client does not read
// proxy environment variables, so point gnokey at the shim instead:
//
//	go run ./rpcshim            # listens on 127.0.0.1:26657
//	gnokey query bank/balances/<addr> -remote http://127.0.0.1:26657
package main

import (
	"flag"
	"io"
	"log"
	"net/http"
	"time"
)

func main() {
	listen := flag.String("listen", "127.0.0.1:26657", "local listen address")
	upstream := flag.String("upstream", "https://rpc.onyx.testnets.gno.land:443", "upstream RPC base URL")
	flag.Parse()

	client := &http.Client{
		Transport: &http.Transport{Proxy: http.ProxyFromEnvironment},
		Timeout:   60 * time.Second,
	}

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		body, err := io.ReadAll(r.Body)
		if err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
			return
		}
		req, err := http.NewRequest(r.Method, *upstream+r.URL.RequestURI(), bytesReader(body))
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		for k, vs := range r.Header {
			for _, v := range vs {
				req.Header.Add(k, v)
			}
		}
		resp, err := client.Do(req)
		if err != nil {
			http.Error(w, err.Error(), http.StatusBadGateway)
			return
		}
		defer resp.Body.Close()
		for k, vs := range resp.Header {
			for _, v := range vs {
				w.Header().Add(k, v)
			}
		}
		w.WriteHeader(resp.StatusCode)
		_, _ = io.Copy(w, resp.Body)
	})

	log.Printf("rpcshim: %s -> %s", *listen, *upstream)
	log.Fatal(http.ListenAndServe(*listen, nil))
}

type reader struct{ b []byte; i int }

func bytesReader(b []byte) io.Reader { return &reader{b: b} }

func (r *reader) Read(p []byte) (int, error) {
	if r.i >= len(r.b) {
		return 0, io.EOF
	}
	n := copy(p, r.b[r.i:])
	r.i += n
	return n, nil
}
