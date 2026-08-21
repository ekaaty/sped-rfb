#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

## @file check-version.py
## @brief Script to check SPED program versions from Gov.br API.

import argparse
import json
import os
import re
import sys
import urllib.request

PROGRAM_MAPPING = {
    "ecd": "ecd",
    "ecd-contabil": "ecd",
    "ecd_contabil": "ecd",
    "ecf": "ecf",
    "ecf-irpj": "ecf",
    "ecf_irpj": "ecf",
    "efd-contribuicoes": "efd-contribuicoes",
    "efd-icms-ipi": "efd-icms-ipi",
    "efd-pis-cofins": "efd-contribuicoes",
    "efd_contribuicoes": "efd-contribuicoes",
    "efd_icms_ipi": "efd-contribuicoes",
    "efd_pis_cofins": "efd-contribuicoes",
    "sped-contabil": "ecd",
    "sped-contribuicoes": "efd-contribuicoes",
    "sped-ecf": "ecf",
    "sped-fiscal": "efd-icms-ipi",
    "sped_contabil": "ecd",
    "sped_contribuicoes": "efd-contribuicoes",
    "sped_ecf": "ecf",
    "sped_fiscal": "efd-icms-ipi",
}

API_TEMPLATE_URL = "https://www.gov.br/sped/++api++/pt-br/assuntos/comunicados/{programa}/@querystring-search"
VERSION_PATTERN = re.compile(r"\b\d+\.\d+\.\d+[a-zA-Z]?\b")

headers = {
    "User-Agent": "Mozilla/5.0 (X11; Linux x86_64; rv:153.0) Gecko/20100101 Firefox/153.0",
    "Accept": "application/json",
    "Content-Type": "application/json",
    "Origin": "https://www.gov.br",
    "Connection": "keep-alive"
}

payload = {
    "metadata_fields": ["modified", "effective", "created", "review_state", "alt"],
    "b_size": 24,
    "limit": 10000000000,
    "sort_on": "getObjPositionInParent",
    "query": [{"i": "path", "o": "plone.app.querystring.operation.string.relativePath", "v": "::1"}],
    "b_start": 0
}

def log_debug(message, debug_mode):
    if debug_mode:
        print(f"::debug::{message}", file=sys.stderr)

def get_program_version(program_input, debug_mode=False):
    key = program_input.strip().lower()
    target_program = PROGRAM_MAPPING.get(key, key)
    target_url = API_TEMPLATE_URL.format(programa=target_program)
    json_data = json.dumps(payload).encode('utf-8')

    log_debug(f"Request URL: {target_url}", debug_mode)
    log_debug(f"Request Payload: {payload}", debug_mode)

    try:
        req = urllib.request.Request(target_url, data=json_data, headers=headers, method="POST")
        with urllib.request.urlopen(req, timeout=15) as response:
            status = response.status
            log_debug(f"Response Status: {status}", debug_mode)
            if status != 200:
                return None
            raw_data = response.read().decode('utf-8')
            log_debug(f"Response Body: {raw_data[:500]}...", debug_mode)
            data = json.loads(raw_data)

        for item in data.get("items", []):
            title_up = item.get("title", "").upper()
            if "TABELA" in title_up or "NOTA TÉCNICA" in title_up:
                if "VERSÃO" not in title_up and "VERSAO" not in title_up:
                    continue
            if any(kwd in title_up for kwd in ["VERSÃO", "VERSAO", "PROGRAMA", "PVA"]):
                found_version = VERSION_PATTERN.search(title_up)
                if found_version:
                    return found_version.group(0)
    except Exception as e:
        log_debug(f"Request failure for {target_program}: {e}", debug_mode)
        return None
    return None

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Check SPED program versions from Gov.br API.")
    parser.add_argument("-D", "--debug", action="store_true", help="Enable debug output for requests and API responses")
    parser.add_argument("--json", action="store_true", help="Output results in JSON format (implies --all)")
    parser.add_argument("--all", action="store_true", help="Check all main programs")
    parser.add_argument("program", nargs="?", help="Target RFB program")

    args = parser.parse_args()

    if args.json:
        args.all = True

    if not args.all and not args.program:
        parser.print_help()
        sys.exit(1)

    official_programs = ["ecd-contabil", "ecf-irpj", "efd-pis-cofins", "efd-icms-ipi"]

    if args.all:
        result = {}
        for prog in official_programs:
            v = get_program_version(prog, args.debug)
            result[prog] = v if v else "Not found"

        if args.json:
            print(json.dumps(result, indent=2, ensure_ascii=False))
        else:
            for k, v in result.items():
                print(f"{k}: {v}")
        sys.exit(0)

    final_version = get_program_version(args.program, args.debug)

    if final_version:
        print(final_version)
        github_output = os.environ.get("GITHUB_OUTPUT")
        if github_output:
            with open(github_output, "a") as f:
                f.write(f"VERSION={final_version}\n")
    else:
        log_debug(f"Version for '{args.program}' not found.", args.debug)
        sys.exit(1)
