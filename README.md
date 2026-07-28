# SPED-RFB
---

Este projeto tem como finalidade empacotar para distribuição para os diversos 
sistemas GNU/Linux os programas fornecidos pela Receita Federal do Brasil (RFB).

## Sistema Público de Escrituração Digital - SPED

O SPED, abreviação de **Sistema Público de Escrituração Digital** tem como 
objetivo unificar a recepção, validação, armazenamento e autenticação de livros
e documentos integrantes das escriturações contábil e fiscal das 
[pessoas jurídicas](
    https://pt.wikipedia.org/wiki/Pessoas_jur%C3%ADdicas "Pessoas jurídicas"
), através de um fluxo computadorizado de informações. O SPED também visa 
facilitar a fiscalização, integrando informações de interesse dos governos 
federal e estadual.

O projeto SPED é composto pelas seguintes escriturações:

- EFD – Escrituração Fiscal Digital;
    - [EFD ICMS/IPI](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/efd-icms-ipi);
    - [EFD PIS/COFINS (Contribuições)](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/efd-contribuicoes);
    - [EFD-Reinf](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/efd-reinf);
- [ECD – Escrituração Contábil Digital](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/ecd);
- [ECF – Escrituração Contábil Fiscal](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/ecf);
- [e-Financeira](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/e-financeira)
- [eSocial](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/esocial);
- [Central de Balanços](https://www.gov.br/sped/pt-br/assuntos/escrituracoes-digitais/central-de-balancos);

Acesse o [Portal do SPED no gov.br](https://www.gov.br/sped/pt-br) para mais
informações.

A Receita Federal do Brasil fornece aplicativos para a geração e validação de 
arquivos de transferência eletrônica para as escriturações do SPED de acordo com
a tabela a seguir:

|Componente               |Descrição                                    |
|-------------------------|---------------------------------------------|
|Sped EFD (Fiscal)        |Gerador de EFD para ICMS/IPI                 |
|Sped EFD (Contribuições) |Gerador de EFD para PIS/COFINS               |
|Sped ECD (Contábil)      |Validador/Assinador para ECD                 |
|Sped ECF (Contábil/IRPJ) |Validador/Assinador para ECF/IRPJ            |

## Pré-requisitos

Antes de começar, verifique se o seu computador atende aos seguintes requisitos:
* Possui uma versão 64 bits do GNU/Linux instalada: `x86_64, amd64`. Para saber 
qual a sua arquitetura execute o seguinte comando:
    ```
    uname -a
    ```
* O seu sistema possui uma interface gráfica instalada: `KDE Plasma, Gnome, XFCE, etc.` 
* O seu sistema GNU/Linux está executando uma distribuição compatível:
    * [Fedora 43+](https://getfedora.org)
    * [Ekaaty 9+](https://ekaaty.com)
    * [Alma Linux 10+](https://almalinux.org)
    * [Rocky Linux 10+](https://rockylinux.org)(via CentOS Stream)

## Instalando os aplicativos SPED
Este repositório não é intencionado para ser uma fonte de instalação dos programas
do SPED. Para instalar os aplicativos do SPED em sua máquina com uma distribuição
GNU/Linux compatível com este projeto, siga estas etapas:

### Fedora e Ekaaty (usando DNF):
Execute os seguintes comandos em seu terminal para habilitar o repositório 
Copr e instalar as aplicações:

```bash
sudo dnf copr enable ekaaty/sped-rfb
sudo dnf install --refresh sped-*
```

## Licenciamento
- **Infraestrutura de Build & Scripts**: Todas as configurações de compilação (
`CMakeLists.txt`, `CMakePresets.json`), scripts de integração com o COPR (
`.copr/Makefile`) e modelos de empacotamento (`*.spec.in`) desenvolvidos para 
este repositório estão licenciados sob a **GNU General Public License v2.0 ou 
posterior** (`GPL-2.0-or-later`).

- **Aplicações SPED**: Cada pasta de aplicação do SPED mantém suas licenças de 
software originais e arquivos `COPYRIGHT` conforme fornecidos por seus 
respectivos autores/distribuidores.
