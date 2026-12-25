<%@ Page Title="তালিকা" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="List.aspx.cs" Inherits="ECommerce.Admin.List" %>
<asp:Content ContentPlaceHolderID="Main" runat="server">
<a class="btn btn-outline-success mb-3" runat="server" href="~/Default.aspx">← ড্যাশবোর্ড</a>
<div class="table-responsive"><asp:GridView ID="gvList" runat="server" CssClass="table" EmptyDataText="কোনো তথ্য নেই।" /></div>
</asp:Content>
